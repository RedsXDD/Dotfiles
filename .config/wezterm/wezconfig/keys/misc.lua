local M = {}

local wezterm = require("wezterm")
local notify = require("wezconfig.utils.notify")
local act = wezterm.action

M.events = {
    ["reload_config"] = function()
        wezterm.reload_configuration()
        notify({ msg = "Successfully reloaded config." })
    end,

    ["toggle_tab_bar"] = function(window)
        local overrides = window:get_config_overrides() or {}

        overrides.enable_tab_bar = not overrides.enable_tab_bar
        overrides.hide_tab_bar_if_only_one_tab = not overrides.enable_tab_bar
        window:set_config_overrides(overrides)
    end,
}

function M.setup()
    return {
        {
            key = "g",
            mods = "LEADER",
            action = wezterm.action.ShowDebugOverlay,
        },
        {
            key = "R",
            mods = "LEADER|SHIFT",
            action = act.EmitEvent("reload_config"),
        },
        {
            key = "b",
            mods = "LEADER",
            action = act.EmitEvent("toggle_tab_bar"),
        },
        {
            key = "d",
            mods = "LEADER",
            action = act.DetachDomain({ DomainName = "unix" }),
        },
    }
end

return M
