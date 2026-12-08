local M = {}

local wezterm = require("wezterm")
local notify = require("wezconfig.utils.notify")
local act = wezterm.action

M.events = {
    ["update_plugins"] = function()
        notify({ msg = "Updating plugins ..." })
        wezterm.plugin.update_all()
        wezterm.reload_configuration()
        notify({ msg = "Successfully updated all plugins." })
    end,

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

    ---@param window Window
    ["toggle-leader"] = function(window)
        local overrides = window:get_config_overrides() or {}
        local state = not overrides.leader

        overrides.leader = state
                and { key = "_", mods = "CTRL|SHIFT|ALT|SUPER" }
            or nil

        notify({
            msg = (not state and "Enabled" or "Disabled") .. " leader key.",
        })
        window:set_config_overrides(overrides)
    end,
}

function M.setup()
    return {
        {
            key = "P",
            mods = "LEADER|SHIFT",
            action = act.EmitEvent("update_plugins"),
        },
        {
            key = "g",
            mods = "LEADER",
            action = wezterm.action.ShowDebugOverlay,
        },
        {
            key = "R",
            mods = "CTRL|SHIFT",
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
        {
            key = "F12",
            mods = "NONE",
            action = act.EmitEvent("toggle-leader"),
        },
        {
            key = "!",
            mods = "LEADER|SHIFT",
            action = wezterm.action.ActivateCommandPalette,
        },
        {
            key = ".",
            mods = "LEADER",
            action = wezterm.action.CharSelect({
                copy_on_select = true,
                copy_to = "ClipboardAndPrimarySelection",
            }),
        },
        {
            key = "q",
            mods = "LEADER",
            action = wezterm.action.QuickSelect,
        },
        {
            key = "w",
            mods = "LEADER",
            action = act.ShowTabNavigator,
        },
    }
end

return M
