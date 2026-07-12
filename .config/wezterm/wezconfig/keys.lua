local wezterm = require("wezterm")
local M = {
    LeaderKey = "A",
}

M.events = {
    ["reload_config"] = function() wezterm.reload_configuration() end,
    ["toggle_tab_bar"] = function(window)
        local overrides = window:get_config_overrides() or {}
        overrides.enable_tab_bar = not overrides.enable_tab_bar
        window:set_config_overrides(overrides)
    end,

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
            overrides.window_background_opacity = 0.5
        else
            overrides.window_background_opacity = nil
        end

        window:set_config_overrides(overrides)
    end,
}

for event, callback in pairs(M.events) do
    assert(type(callback) == "function")
    wezterm.on(event, callback)
end

---@param config Config
function M.setup(config)
    local act = wezterm.action
    local vimkeys = {
        H = "Left",
        J = "Down",
        K = "Up",
        L = "Right",
    }

    config.disable_default_key_bindings = true
    config.keys = config.keys or {}
    config.key_tables = config.key_tables or {}
    config.leader = {
        key = string.lower(M.LeaderKey),
        mods = "CTRL",
        timeout_milliseconds = 2000,
    }

    -- LEADER + number to activate tab at index i.
    for i = 0, 9 do
        local index = i
        if not config.tab_and_split_indices_are_zero_based then
            index = index - 1
        end

        table.insert(config.keys, {
            key = tostring(i),
            mods = "LEADER",
            action = wezterm.action.ActivateTab(index),
        })
    end

    local keys = {
        -- Leader Key.
        {
            key = string.lower(M.LeaderKey),
            mods = "LEADER|CTRL",
            action = act.SendKey({
                key = string.lower(M.LeaderKey),
                mods = "CTRL",
            }),
        },

        -- Debug.
        {
            key = "g",
            mods = "LEADER",
            action = wezterm.action.ShowDebugOverlay,
        },

        -- VI mode.
        { key = "Space", mods = "LEADER", action = act.ActivateCopyMode },
        {
            key = "/",
            mods = "LEADER",
            action = act.Search({ CaseSensitiveString = "" }),
        },

        -- Clipboard.
        { key = "y", mods = "ALT", action = act.CopyTo("Clipboard") },
        { key = "p", mods = "ALT", action = act.PasteFrom("Clipboard") },

        -- Font.
        { key = "-", mods = "CTRL", action = act.DecreaseFontSize },
        { key = "=", mods = "CTRL", action = act.IncreaseFontSize },
        { key = "0", mods = "CTRL", action = act.ResetFontSize },
        {
            key = "R",
            mods = "LEADER|SHIFT",
            action = act.EmitEvent("reload_config"),
        },

        -- Opacity.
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

        -- Panes.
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

        -- Tabs.
        { key = "[", mods = "ALT", action = act.ActivateTabRelative(-1) },
        { key = "]", mods = "ALT", action = act.ActivateTabRelative(1) },
        {
            key = "b",
            mods = "LEADER",
            action = act.EmitEvent("toggle_tab_bar"),
        },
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

    for _, key in pairs(keys) do
        table.insert(config.keys, key)
    end

    config.key_tables.resize_pane = {
        { key = "Escape", action = "PopKeyTable" },
    }
    for vimkey, direction in pairs(vimkeys) do
        local key = string.lower(vimkey)

        table.insert(config.keys, {
            mods = "CTRL",
            key = key,
            action = act.ActivatePaneDirection(direction),
        })

        table.insert(config.key_tables.resize_pane, {
            key = key,
            action = act.AdjustPaneSize({ direction, 1 }),
        })
    end
end

return M
