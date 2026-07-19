local M = {}
local wezterm = require("wezterm")
local act = wezterm.action

M.events = {
    ["reduce_opacity"] = function(window)
        local overrides = window:get_config_overrides() or {}

        if not overrides.window_background_opacity then
            overrides.window_background_opacity = 1
        end

        overrides.window_background_opacity =
            math.max(0, overrides.window_background_opacity - 0.05)
        window:set_config_overrides(overrides)
    end,

    ["increase_opacity"] = function(window)
        local overrides = window:get_config_overrides() or {}

        if not overrides.window_background_opacity then
            overrides.window_background_opacity = 1
        end

        overrides.window_background_opacity =
            math.min(overrides.window_background_opacity + 0.05, 1)
        window:set_config_overrides(overrides)
    end,

    ["toggle_opacity"] = function(window)
        local overrides = window:get_config_overrides() or {}

        if not overrides.window_background_opacity then
            overrides.window_background_opacity =
                require("wezconfig").transparency
        else
            overrides.window_background_opacity = nil
        end

        window:set_config_overrides(overrides)
    end,
}

function M.setup()
    return {
        {
            key = "-",
            mods = "CTRL|ALT",
            action = act.EmitEvent("reduce_opacity"),
        },
        {
            key = "=",
            mods = "CTRL|ALT",
            action = act.EmitEvent("increase_opacity"),
        },
        {
            key = "0",
            mods = "CTRL|ALT",
            action = act.EmitEvent("toggle_opacity"),
        },
    }
end

return M
