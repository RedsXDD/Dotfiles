-- HACK: Inform LuaLS that `vis` is injected at runtime
require("vis")
---@type any
_G.vis = _G.vis
local pattern = nil
local matches = {}
local style_compat = require("plugins/style-compat")
local M = {
    style = "bold,reverse,keep_attribute",
    keys = {
        forward = "s",
        backward = "S",
    },
}

local function pattern_iterator(content, pattern_arg)
    local offset = 1
    return function()
        local starts, ends = string.find(content, pattern_arg, offset)
        if starts == nil then return nil end
        offset = (ends or 0) + 1
        return starts, ends
    end
end

local function cursor_on_match(win)
    local pos = win.selection.pos
    for _, range in ipairs(matches) do
        if pos >= range.start and pos <= range.finish then return true end
    end
    return false
end

local function range_in_viewport(viewport, range)
    return range.start >= viewport.bytes.start
        and range.finish <= viewport.bytes.finish
end

local function highlight(win)
    if not cursor_on_match(win) then
        matches = {}
        return
    end

    local style_id = style_compat.id(99)
    style_compat.define(win, style_id, M.style)
    for _, range in ipairs(matches) do
        if range_in_viewport(win.viewport, range) then
            win:style(style_id, range.start, range.finish)
        end
    end
end

local function collect_matches()
    local file = vis.win.file
    local content = file:content(0, file.size)
    matches = {}
    for starts, ends in pattern_iterator(content, pattern) do
        table.insert(matches, { start = starts - 1, finish = ends - 1 })
    end
end

local function sneak(search_char, keys)
    if #keys < 2 then
        pattern = nil
        return -1
    end
    vis:feedkeys(search_char .. keys .. "<Enter>")
    pattern = keys
    collect_matches()
    return 2
end

vis.events.subscribe(vis.events.WIN_HIGHLIGHT, function(win) highlight(win) end)
vis:map(
    vis.modes.NORMAL,
    M.keys.forward,
    function(keys) return sneak("/", keys) end
)

vis:map(
    vis.modes.NORMAL,
    M.keys.backward,
    function(keys) return sneak("?", keys) end
)

return M
