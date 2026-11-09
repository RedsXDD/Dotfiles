local M = {}
local wezterm = require("wezterm")
local act = wezterm.action
local smart_splits = wezterm.plugin.require(
    "https://github.com/smart-splits-nvim/backend-wezterm"
)

function M.setup(config)
    config.key_tables = config.key_tables or {}
    config.key_tables.resize_mode = {
        { key = "Escape", action = "PopKeyTable" },
    }

    for vimkey, direction in pairs({
        H = "Left",
        J = "Down",
        K = "Up",
        L = "Right",
    }) do
        local key = string.lower(vimkey)
        table.insert(config.key_tables.resize_mode, {
            key = key,
            action = act.AdjustPaneSize({ direction, 1 }),
        })
    end

    smart_splits.apply_to_config(config, {
        block_nav_on_zoom = true,
        modifiers = {
            move = "CTRL",
            resize = "META",
        },
        direction_keys = {
            move = { "h", "j", "k", "l" },
            resize = { "LeftArrow", "DownArrow", "UpArrow", "RightArrow" },
        },
    })

    return {
        { key = "z", mods = "LEADER", action = act.TogglePaneZoomState },
        {
            key = "-",
            mods = "LEADER",
            action = act.SplitPane({
                direction = "Right",
                size = { Percent = 50 },
            }),
        },
        {
            key = "_",
            mods = "LEADER|SHIFT",
            action = act.SplitPane({
                direction = "Down",
                size = { Percent = 50 },
            }),
        },
        {
            key = "m",
            mods = "LEADER",
            action = act.PaneSelect({ mode = "MoveToNewTab" }),
        },
        {
            key = "x",
            mods = "LEADER",
            action = act.CloseCurrentPane({ confirm = true }),
        },
        {
            key = "r",
            mods = "LEADER",
            action = act.ActivateKeyTable({
                one_shot = false,
                name = "resize_mode",
            }),
        },
    }
end

return M
