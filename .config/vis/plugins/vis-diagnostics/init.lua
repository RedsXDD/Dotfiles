-- Diagnostics on the status line: the cursor line's problem and the file's totals.
-- REF: https://github.com/w0x7y/w0x7y.dots/blob/main/vis/config/diagnostics.lua
local M = {
    -- Whether to draw severity letters.
    draw_letters = false,

    -- Cells between a line's end and it's pill: where the newline shows, and a space
    gap = 1,

    -- Draws with win:text_pos, from w0x7y's vis-gitsigns' patches/text_pos.patch
    cap = {
        left = "\u{e0b6}",
        right = "\u{e0b4}",

        -- left = "",
        -- right = "",

        -- left = "",
        -- right = "",

        -- left = "",
        -- right = "",

        -- left = "",
        -- right = "",

        -- left = "",
        -- right = "",
    },

    -- Indexed by LSP severity.
    names = { "error", "warning", "info", "hint" },
    styles = {
        letters = { "[E]", "[W]", "[I]", "[H]" },
        messages = {
            "fore:red",
            "fore:yellow",
            "fore:blue",
            "fore:cyan",
        },
    },
}

local has_lspc, lspc = pcall(require, "plugins/vis-lspc")
assert(
    has_lspc,
    string.format(
        "\n%s\n%s",
        "Failed to load vis-lspc!",
        [[Maybe consider opening vis with a file path ¯\_(ツ)_/¯]]
    )
)

-- Styles on vis 0.9 (per window, fixed ids) and later (in vis.ui, free ids)
local style_compat = {}
function style_compat.id(fallback)
    return vis.ui.style_push and vis.ui:style_push() or fallback
end
function style_compat.define(win, id, style)
    if vis.ui.style_define then return vis.ui:style_define(id, style) end
    return win:style_define(id, style)
end

-- A file's diagnostics from all its servers
local function diagnostics(file)
    local open = file and file.path and lspc.open_files[file.path]
    local all = {}
    for _, list in pairs(open and open.diagnostics or {}) do
        for _, diagnostic in ipairs(list) do
            all[#all + 1] = diagnostic
        end
    end
    return all
end

local function severity(diagnostic)
    local s = diagnostic.severity
    return M.names[s] and s or 1 -- lspc treats a missing severity as an error too
end

-- More severe first, then further left
local function worse(a, b)
    local sa, sb = severity(a), severity(b)
    return sa < sb
        or (sa == sb and a.range.start.character < b.range.start.character)
end

-- Normal mode only, like the blame: hidden in insert, replace and visual mode.
-- Operator-pending counts as normal, or dw would flicker, and a : or / prompt keeps
-- them: it's insert mode in a window vis:windows() skips
local function shown()
    if
        vis.mode == vis.modes.NORMAL
        or vis.mode == vis.modes.OPERATOR_PENDING
    then
        return true
    end
    for win in vis:windows() do
        if win == vis.win then return false end
    end
    return true
end

-- The text the servers last got, including lspc's own sends
vis.events.subscribe(
    lspc.events.LS_DID_OPEN,
    function(_, file)
        lspc.open_files[file.path].sent = file:content(0, file.size)
    end
)
vis.events.subscribe(lspc.events.LS_INITIALIZED, function(ls)
    local send = ls.send_did_change
    function ls:send_did_change(file)
        send(self, file)
        lspc.open_files[file.path].sent = file:content(0, file.size)
    end
end)

-- vis has no mode or change event, so check each redraw. Index 1: before lspc draws
local showing, highlight = true, nil
vis.events.subscribe(vis.events.WIN_HIGHLIGHT, function(win)
    if shown() ~= showing then
        showing = not showing
        if showing then
            lspc.highlight_diagnostics = highlight
        else
            highlight, lspc.highlight_diagnostics =
                lspc.highlight_diagnostics, nil
        end
    end
    local file = win.file
    local open = showing
        and win == vis.win
        and file.path
        and lspc.open_files[file.path]
    -- shortcut: copies the buffer each redraw, use a change event if vis adds one
    if not open or file:content(0, file.size) == open.sent then return end
    for ls in pairs(open.language_servers) do
        ls:send_did_change(file)
        ls:request_diagnostics(win)
    end
end, 1)

-- A line's width in cells, tabs to the next stop, to follow wrapped lines
local function width(line, tabwidth)
    local col = 0
    for char in line:gmatch("[%z\1-\127\192-\255][\128-\191]*") do
        col = (char == "\t" and col + tabwidth - col % tabwidth or col + 1) --[[@as integer]]
    end
    return col
end

-- Each line's worst problem, on the line it starts
local function worst_by_line(file)
    local by = {}
    for _, diagnostic in ipairs(diagnostics(file)) do
        local line = diagnostic.range.start.line + 1
        if not by[line] or worse(diagnostic, by[line]) then
            by[line] = diagnostic
        end
    end
    return by
end

-- A problem's pill as { text, style } parts, cut with … to fit room cells, and its width
local function pill(diagnostic, room)
    local letters = "" --[[@as string]]

    ---@diagnostic disable-next-line: unnecessary-if
    if M.draw_letters then
        letters = M.styles.letters[severity(diagnostic)] .. " "
    end
    local style = M.styles.messages[severity(diagnostic)] --[[@as string]]
    local tint = style:match("back:(#%x+)") or style:match("back:(%a+)") -- the caps, where the theme gives the pill a background
    local caps = tint and 2 or 0
    local text = tostring(diagnostic.message):gsub("%s*\n%s*", " ")
    local cells = utf8.len(text) or #text
    if room - caps < 6 then
        return nil, 0
    elseif cells > room - caps then
        text = text:sub(
            1,
            utf8.offset(text, (room - caps) --[[@as integer]]) - 1
        ) .. "…"
        cells = (room - caps) --[[@as integer]]
    end
    if not tint then return { { letters, style }, { text, style } }, cells end
    local cap = "fore:" .. tint
    return {
        { M.cap.left, cap },
        { letters, style },
        { text, style },
        { M.cap.right, cap },
    },
        cells + caps
end

-- A line's end on screen: its last row's column, in a view vw wide
local function line_end(line, tabwidth, vw)
    local cells = width(line, tabwidth)
    return math.floor(cells / vw), cells % vw
end

local STYLE = style_compat.id(60)
vis.events.subscribe(vis.events.UI_DRAW, function()
    if not shown() then return end
    for win in vis:windows() do
        local viewport = win.viewport
        local vw = viewport.width
        if win.text_pos and vw > 0 then
            local by = worst_by_line(win.file)
            local lines, tabwidth = win.file.lines, win.options.tabwidth or 8
            local sidebar = win.width - vw
            local row = 0
            for n = viewport.lines.start, viewport.lines.finish do
                if row >= viewport.height then break end
                local text = lines[n] or ""
                local down, col = line_end(text, tabwidth, vw)
                if by[n] then
                    local x = col + M.gap
                    for _, part in ipairs(pill(by[n], vw - x) or {}) do
                        style_compat.define(win, STYLE, part[2])
                        win:text_pos(STYLE, sidebar + x, row + down, part[1])
                        x = x + (utf8.len(part[1]) or 0)
                    end
                end
                row = row + down + 1
            end
        end
    end
end)

-- vis-gitsigns' blame goes after the pill.
local gitsigns = package.loaded["plugins/vis-gitsigns"]
if gitsigns then
    gitsigns.blame_after = function(win, line)
        local diagnostic = shown() and worst_by_line(win.file)[line]
        if not diagnostic then return 0 end
        local vw = win.viewport.width
        local _, col =
            line_end(win.file.lines[line] or "", win.options.tabwidth or 8, vw)
        local _, cells = pill(diagnostic, vw - col - M.gap)
        return M.gap + cells
    end
end

return M
