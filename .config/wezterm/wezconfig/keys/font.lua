local M = {}
local wezterm = require("wezterm")
local act = wezterm.action

function M.setup()
    return {
        { key = "-", mods = "CTRL", action = act.DecreaseFontSize },
        { key = "=", mods = "CTRL", action = act.IncreaseFontSize },
        { key = "0", mods = "CTRL", action = act.ResetFontSize },
    }
end

return M
