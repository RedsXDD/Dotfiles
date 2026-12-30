-- HACK: Inform LuaLS that `vis` is injected at runtime
require("vis")
---@type any
_G.vis = _G.vis

local paw = {}
local style_compat = require("plugins/style-compat")

-- match the modes to their names
local modes = {
    [vis.modes.NORMAL] = "NORMAL",
    [vis.modes.OPERATOR_PENDING] = "NORMAL",
    [vis.modes.VISUAL] = "VISUAL",
    [vis.modes.VISUAL_LINE] = "V-LINE",
    [vis.modes.INSERT] = "INSERT",
    [vis.modes.REPLACE] = "REPLACE",
}

-- default configuration options
paw.config = {
    style_normal = "fore:black,back:blue",
    style_visual = "fore:black,back:yellow",
    style_insert = "fore:black,back:green",
    style_replace = "fore:black,back:magenta",

    separator_left = " ",
    separator_right = " « ",

    modules_left = {
        "mode",
        "file",
    },
    modules_right = {
        "flags",
        "syntax",
        "percent",
        "progress",
    },
}

-- override config
function paw.setup(opt)
    if opt then
        for k, v in pairs(opt) do
            paw.config[k] = v
        end
    end
end

-- module definition functions
local modules = {}

modules.mode = function(c)
    local mode = modes[vis.mode]
    if mode ~= "" and vis.win == c.win then
        c.modelength = #mode + 1
        table.insert(c.parts, " " .. mode .. " ")
    end
end

modules.file = function(c)
    local win = c.win
    table.insert(
        c.parts,
        (win.file.name or "[No Name]"):gsub("^/home/%w+/", "~/")
            .. (win.file.modified and " [+]" or "")
            .. (vis.recording and " @" or "")
    )
end

modules.syntax = function(c)
    local syn = c.win.syntax
    table.insert(c.parts, syn)
end

modules.flags = function(c)
    local keys = vis.input_queue
    local count = vis.count
    if keys ~= "" then
        table.insert(c.parts, keys)
    elseif count then
        table.insert(c.parts, count)
    end
end

modules.percent = function(c)
    local file = c.win.file
    local selection = c.win.selection
    local size = file.size
    local pos = selection.pos or 0
    table.insert(
        c.parts,
        (size == 0 and "0" or math.ceil(pos / size * 100)) .. "%"
    )
end

modules.progress = function(c)
    local selection = c.win.selection
    table.insert(c.parts, selection.line .. ", " .. selection.col)
end

-- check and build the modules
local function build(win, list)
    local parts = {}
    local c = { win = win, parts = parts }

    for _, m in ipairs(list) do
        local module = modules[m]
        if module then
            module(c)
        else
            vis:message("unknown module: " .. m)
        end
    end
    return parts, c.modelength
end

local style_normal = style_compat.id(69 + 1)
local style_visual = style_compat.id(69 + 2)
local style_insert = style_compat.id(69 + 3)
local style_replace = style_compat.id(69 + 4)

-- assemble the statusbar
vis.events.subscribe(vis.events.WIN_STATUS, function(win)
    local left_parts, modelen = build(win, paw.config.modules_left)
    local right_parts = build(win, paw.config.modules_right)
    local left = table.concat(left_parts, paw.config.separator_left) .. " "
    local right = " "
        .. table.concat(right_parts, paw.config.separator_right)
        .. " "
    win:status(left, right)

    -- thank you @dther!: https://github.com/martanne/vis/pull/1180
    style_compat.define(win, style_normal, paw.config.style_normal)
    style_compat.define(win, style_visual, paw.config.style_visual)
    style_compat.define(win, style_insert, paw.config.style_insert)
    style_compat.define(win, style_replace, paw.config.style_replace)

    local modestyle = {
        [vis.modes.NORMAL] = style_normal,
        [vis.modes.OPERATOR_PENDING] = style_normal,
        [vis.modes.VISUAL] = style_visual,
        [vis.modes.VISUAL_LINE] = style_visual,
        [vis.modes.INSERT] = style_insert,
        [vis.modes.REPLACE] = style_replace,
    }

    local style = modestyle[vis.mode]
    if style and vis.win == win and modelen then
        for c = 0, modelen do
            win:style_pos(style, c, win.height - 1)
        end
    end
end)

return paw
