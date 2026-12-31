-- HACK: Inform LuaLS that `vis` is injected at runtime
require("vis")
---@type any
_G.vis = _G.vis
local style_compat = require("plugins/style-compat")

local M = {
    options = {
        exchange = { "cx", "X" },
        clear = "cxc",
        line = "cxx",
        style = "fore:yellow,reverse",
    },
}

local progname = ...
local marked_range = {}
local style_id = style_compat.id(99)
vis.events.subscribe(vis.events.WIN_HIGHLIGHT, function(win)
    local range = marked_range[win.file]
    if range then
        style_compat.define(win, style_id, M.options.style)
        win:style(style_id, range.start, range.finish - 1)
    end
end)

local function exchange(file, range, pos)
    if not marked_range[file] then
        marked_range[file] = range
        return pos
    end
    local first, second, offset
    if range.start < marked_range[file].start then
        first, second = range, marked_range[file]
    else
        first, second = marked_range[file], range
        offset = (range.finish - range.start)
            - (marked_range[file].finish - marked_range[file].start)
    end
    if first.finish > second.start and first.finish < second.finish then
        -- if they overlap:
        return pos
    end
    local c1 = file:content(first)
    local c2 = file:content(second)
    local nl1 = c1:match("\n$")
    local nl2 = c2:match("\n$")
    -- If only one of the ranges is linewise, we need to insert extra newlines to make them both linewise.
    local linewise1 = nl1 ~= nl2 and nl1 or ""
    local linewise2 = nl1 ~= nl2 and nl2 or ""
    if first.finish >= second.finish then
        -- if one is fully contained in the other:
        file:delete(first)
        file:insert(first.start, linewise1 and (c2 .. linewise1) or c2)
        if marked_range[file].start <= range.start then
            -- if the marked one is larger:
            offset = marked_range[file].start - range.start
        end
    else
        file:delete(second)
        file:insert(
            second.start,
            (linewise1 or linewise2) and (linewise1 .. c1 .. linewise2) or c1
        )
        file:delete(first)
        file:insert(
            first.start,
            (linewise1 or linewise2) and (linewise2 .. c2 .. linewise1) or c2
        )
    end
    marked_range[file] = nil
    return range.start + (offset or 0)
end

local function exchange_clear(file, _, pos)
    marked_range[file] = nil
    return pos
end

local function operator(handler, no_range)
    local id = vis:operator_register(handler)
    return id >= 0
        and function()
            vis:operator(id)
            if no_range then
                -- any motion would do:
                vis:motion(0)
            end
        end
end

--- Prefix msg with the plugin tag "|@<progname>| ".
--- Guarantees that the very first character after "|@<progname>| " is lowercase.
--- Guarantees "|@<progname>| " only appears once per call.
--- @return string tagged message
--- @param msg string message text (embedded tags are stripped first)
local function h(msg)
    local tag = string.format("|@%s| ", progname)
    --- Escape every Lua magic character so the tag matches literally.
    local tag_pattern = tag:gsub("[%^%$%(%)%.%[%]%*%+%-%?]", "%%%1")
    --- Strip embedded tags from msg BEFORE prepending our own.
    msg = (msg:gsub(tag_pattern, "")) -- parens: drop gsub's match count
    return string.format("%s%s%s", tag, msg:sub(1, 1):lower(), msg:sub(2))
end

vis.events.subscribe(vis.events.INIT, function()
    local exchange_op = operator(exchange)
    vis:map(
        vis.modes.NORMAL,
        M.options.exchange[1],
        exchange_op,
        h("Exchange two ranges")
    )
    vis:map(
        vis.modes.VISUAL,
        M.options.exchange[2],
        exchange_op,
        h("Exchange two ranges")
    )
    vis:map(vis.modes.NORMAL, M.options.line, M.options.exchange[1] .. "al")
    vis:map(
        vis.modes.NORMAL,
        M.options.clear,
        operator(exchange_clear, true),
        h("Clear range marked by `cx`")
    )
end)

return M
