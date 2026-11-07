local M = {}

local wezterm = require("wezterm")
local notify = require("wezconfig.utils.notify")
local act = wezterm.action

M.events = {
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
            key = "F12",
            mods = "NONE",
            action = act.EmitEvent("toggle-leader"),
        },
    }
end

return M
