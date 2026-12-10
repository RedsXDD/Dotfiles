local M = {}
local wezterm = require("wezterm")
local act = wezterm.action

function M.setup()
    return {
        { key = "Space", mods = "CTRL|SHIFT", action = act.ActivateCopyMode },
        {
            key = "/",
            mods = "LEADER",
            action = act.Search({ CaseSensitiveString = "" }),
        },
        { key = "y", mods = "ALT", action = act.CopyTo("Clipboard") },
        { key = "p", mods = "ALT", action = act.PasteFrom("Clipboard") },
    }
end

return M
