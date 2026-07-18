local M = {}
local wezterm = require("wezterm")
local act = wezterm.action

function M.setup(config)
    config.key_tables = config.key_tables or {}
    config.key_tables.resize_pane = {
        { key = "Escape", action = "PopKeyTable" },
    }

    local ret = {
        { key = "z", mods = "LEADER", action = act.TogglePaneZoomState },
        {
            key = "-",
            mods = "LEADER",
            action = act.SplitHorizontal({ domain = "CurrentPaneDomain" }),
        },
        {
            key = "_",
            mods = "LEADER|SHIFT",
            action = act.SplitVertical({ domain = "CurrentPaneDomain" }),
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
                name = "resize_pane",
            }),
        },
    }

    for vimkey, direction in pairs({
        H = "Left",
        J = "Down",
        K = "Up",
        L = "Right",
    }) do
        local key = string.lower(vimkey)
        table.insert(ret, {
            mods = "CTRL",
            key = key,
            action = act.ActivatePaneDirection(direction),
        })

        table.insert(config.key_tables.resize_pane, {
            key = key,
            action = act.AdjustPaneSize({ direction, 1 }),
        })
    end

    return ret
end

return M
