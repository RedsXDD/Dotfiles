-- HACK: Inform LuaLS that `vis` is injected at runtime
require("vis")
---@type any
_G.vis = _G.vis
local progname = ...
local has_zellij = (os.execute("type zellij >/dev/null 2>/dev/null") == true)

local key_to_direction = {
    vis = {
        h = "prev",
        j = "next",
        k = "prev",
        l = "next",
    },
    zellij = {
        h = "left",
        j = "down",
        k = "up",
        l = "right",
    },
    vis_help = {
        h = "previous",
        j = "next",
        k = "previous",
        l = "next",
    },
    zellij_help = {
        h = "left",
        j = "bottom",
        k = "top",
        l = "right",
    },
}

---@return integer
local function count_vis_windows()
    local count = 0
    for _ in vis:windows() do
        count = count + 1
    end
    return count
end

---@return boolean
local function is_first_win()
    local wins = {}
    for win in vis:windows() do
        table.insert(wins, win)
    end
    return vis.win == wins[1]
end

---@return boolean
local function is_last_win()
    local wins = {}
    for win in vis:windows() do
        table.insert(wins, win)
    end
    return vis.win == wins[#wins]
end

---@noreturn
---@param direction "next" | "prev"
local function visnav(direction)
    local key = (direction == "next") and "j" or "k"
    vis:feedkeys("<C-w>" .. key)
end

---@noreturn
---@param direction "left" | "up" | "down" | "right"
local function zelnav(direction)
    if not has_zellij or os.getenv("ZELLIJ") == nil then return end
    os.execute(
        string.format("zellij action move-focus %s >/dev/null 2>&1", direction)
    )
end

---@noreturn
---@param key "h" | "j" | "k" | "l"
local function nav(key)
    local vis_direction = key_to_direction.vis[key]
    local zellij_direction = key_to_direction.zellij[key]
    local win_count = count_vis_windows()
    local at_edge = (vis_direction == "next" and is_last_win())
        or (vis_direction == "prev" and is_first_win())

    local layout = vis.ui.layout
    local vertical = vis.ui.layouts.VERTICAL
    local horizontal = vis.ui.layouts.HORIZONTAL
    local is_horizontal_movement = (key == "h" or key == "l")
    local navigate_zellij = (layout == vertical and not is_horizontal_movement)
        or (layout == horizontal and is_horizontal_movement)

    if win_count == 1 or at_edge or navigate_zellij then
        zelnav(zellij_direction)
        return
    end

    visnav(vis_direction)
end

---@return function
---@param key "h" | "j" | "k" | "l"
local function n(key)
    return function() nav(key) end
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
    return string.format("%s%s%s", tag, msg:sub(1, 1):upper(), msg:sub(2))
end

---@return string
---@param key "h" | "j" | "k" | "l"
local function key_h(key)
    local vis_direction = key_to_direction.vis_help[key]
    local zellij_direction = key_to_direction.zellij_help[key]
    return h(
        string.format(
            "Navigate to the %s vis window, or move to the %s zellij pane.",
            vis_direction,
            zellij_direction
        )
    )
end

vis.events.subscribe(vis.events.WIN_OPEN, function()
    for key in pairs(key_to_direction.vis) do
        vis:map(
            vis.modes.NORMAL,
            string.format("<C-%s>", key),
            n(key),
            key_h(key)
        )
    end
end)
