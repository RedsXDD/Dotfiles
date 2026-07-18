local M = {}
local wezterm = require("wezterm")
local act = wezterm.action

function M.setup(config)
    local ret = {
        { key = "[", mods = "ALT", action = act.ActivateTabRelative(-1) },
        { key = "]", mods = "ALT", action = act.ActivateTabRelative(1) },
        {
            key = "c",
            mods = "LEADER",
            action = act.SpawnTab("CurrentPaneDomain"),
        },
        {
            key = "X",
            mods = "LEADER|SHIFT",
            action = act.CloseCurrentTab({ confirm = true }),
        },
    }

    -- LEADER + number to activate tab at index i.
    for i = 0, 9 do
        local index = i
        if not config.tab_and_split_indices_are_zero_based then
            index = index - 1
        end

        if index < 0 then goto continue end
        table.insert(ret, {
            key = tostring(i),
            mods = "LEADER",
            action = wezterm.action.ActivateTab(index),
        })
        ::continue::
    end

    return ret
end

return M
