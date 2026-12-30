require("vis")
local progname = ...
local has_zellij = (os.execute("type zellij >/dev/null 2>/dev/null") == true)
local has_json, json = pcall(require, progname .. "/dkjson")
assert(
    has_json,
    string.format(
        "Failed to load dkjson.lua module, make sure you have downloaded it from `%s` and that placed it's placed together with `%s/init.lua` on the same directory.",
        "https://dkolf.de/dkjson-lua/",
        progname
    )
)

local key_to_zellij_direction = {
    h = "left",
    j = "down",
    k = "up",
    l = "right",
}

local key_to_vis_direction = {
    h = "prev",
    j = "next",
    k = "prev",
    l = "next",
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

---@return nil | table
local function get_panes()
    -- NOTE: unnecessary if but oh well.
    if not has_json or not json.decode then return nil end
    local handle = io.popen("zellij action list-panes --json 2>/dev/null")
    if not handle then return nil end
    local json_str = handle:read("*a")
    handle:close()
    local ok, panes = pcall(json.decode, json_str)
    if not ok or type(panes) ~= "table" then return nil end
    return panes
end

---@return nil | table
local function get_focused_pane()
    local panes = get_panes()
    if not panes then return nil end
    for _, pane in ipairs(panes) do
        if pane.is_focused and not pane.is_plugin then return pane end
    end
    return nil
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
    local vis_direction = key_to_vis_direction[key]
    local zellij_direction = key_to_zellij_direction[key]
    local win_count = count_vis_windows()
    local focused = get_focused_pane()
    local at_edge = (vis_direction == "next" and is_last_win())
        or (vis_direction == "prev" and is_first_win())

    local layout = vis.ui.layout
    local vertical = vis.ui.layouts.VERTICAL
    local horizontal = vis.ui.layouts.HORIZONTAL
    local is_horizontal_movement = (key == "h" or key == "l")
    local navigate_zellij = (layout == vertical and not is_horizontal_movement)
        or (layout == horizontal and is_horizontal_movement)

    if win_count == 1 or (at_edge and focused) or navigate_zellij then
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

---@return string
---@param key "h" | "j" | "k" | "l"
local function h(key)
    local vis_direction = key_to_vis_direction[key]
    local zellij_direction = key_to_zellij_direction[key]
    return string.format(
        "|@%s| Navigate to the `%s` vis window, or move to the `%s` zellij pane.",
        progname,
        vis_direction,
        zellij_direction
    )
end

vis.events.subscribe(vis.events.WIN_OPEN, function()
    for key in pairs(key_to_vis_direction) do
        vis:map(vis.modes.NORMAL, string.format("<C-%s>", key), n(key), h(key))
    end
end)
