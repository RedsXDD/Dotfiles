local M = {}
local wezterm = require("wezterm")
local action = wezterm.action

wezterm.on("reload-theme", function(window, pane)
	package.loaded["theme"] = nil

	local success, theme = pcall(require, "theme")
	if success and theme and theme.colors then
		local overrides = window:get_config_overrides() or {}
		overrides.colors = theme.colors
		window:set_config_overrides(overrides)
		wezterm.log_info("Theme reloaded successfully")
	else
		wezterm.log_error("Failed to reload theme:", theme)
	end
end)

wezterm.on("reduce_opacity", function(window)
	local overrides = window:get_config_overrides() or {}

	if not overrides.window_background_opacity then
		overrides.window_background_opacity = 1
	end

	overrides.window_background_opacity = math.max(0, overrides.window_background_opacity - 0.05)

	window:set_config_overrides(overrides)
end)

wezterm.on("increase_opacity", function(window)
	local overrides = window:get_config_overrides() or {}

	if not overrides.window_background_opacity then
		overrides.window_background_opacity = 1
	end

	overrides.window_background_opacity = math.min(overrides.window_background_opacity + 0.05, 1)

	window:set_config_overrides(overrides)
end)

wezterm.on("toggle_opacity", function(window)
	local overrides = window:get_config_overrides() or {}

	if not overrides.window_background_opacity then
		overrides.window_background_opacity = 0.5
	else
		overrides.window_background_opacity = nil
	end

	window:set_config_overrides(overrides)
end)

wezterm.on("toggle_tab_bar", function(window)
	local overrides = window:get_config_overrides() or {}

	if not overrides.enable_tab_bar then
		overrides.enable_tab_bar = true
	else
		overrides.enable_tab_bar = false
	end

	window:set_config_overrides(overrides)
end)

M.leader = { key = "Space", mods = "CTRL", timeout_milliseconds = 2000 }
M.key_tables = {
	resize_pane = {
		{ key = "Escape", action = "PopKeyTable" },
		{ key = "h", action = action.AdjustPaneSize({ "Left", 1 }) },
		{ key = "l", action = action.AdjustPaneSize({ "Right", 1 }) },
		{ key = "k", action = action.AdjustPaneSize({ "Up", 1 }) },
		{ key = "j", action = action.AdjustPaneSize({ "Down", 1 }) },
	},

	activate_pane = {
		{ key = "Escape", action = "PopKeyTable" },
		{ key = "h", action = action.ActivatePaneDirection("Left") },
		{ key = "l", action = action.ActivatePaneDirection("Right") },
		{ key = "k", action = action.ActivatePaneDirection("Up") },
		{ key = "j", action = action.ActivatePaneDirection("Down") },
	},
}

M.keys = {
	{
		key = "Space",
		mods = "LEADER|CTRL",
		action = wezterm.action.SendKey({ key = "Space", mods = "CTRL" }),
	},
	-- Activate VI mode.
	{ key = "Space", mods = "CTRL|SHIFT", action = action.ActivateCopyMode },
	{ key = "/", mods = "LEADER", action = action.Search({ CaseSensitiveString = "" }) },

	-- Clipboard.
	{ key = "y", mods = "ALT", action = action.CopyTo("Clipboard") },
	{ key = "p", mods = "ALT", action = action.PasteFrom("Clipboard") },

	-- Font.
	{ key = "-", mods = "CTRL", action = action.DecreaseFontSize },
	{ key = "=", mods = "CTRL", action = action.IncreaseFontSize },
	{ key = "0", mods = "CTRL", action = action.ResetFontSize },
	{ key = "R", mods = "SHIFT|CTRL", action = wezterm.action.EmitEvent("reload-theme") },

	-- Opacity.
	{ key = "-", mods = "CTRL|ALT", action = action.EmitEvent("reduce_opacity") },
	{ key = "=", mods = "CTRL|ALT", action = action.EmitEvent("increase_opacity") },
	{ key = "0", mods = "CTRL|ALT", action = action.EmitEvent("toggle_opacity") },

	-- Panes.
	{ key = "z", mods = "LEADER", action = wezterm.action.TogglePaneZoomState },
	{ key = "-", mods = "LEADER", action = action.SplitHorizontal({ domain = "CurrentPaneDomain" }) },
	{ key = "_", mods = "LEADER|SHIFT", action = action.SplitVertical({ domain = "CurrentPaneDomain" }) },
	{ key = "x", mods = "LEADER", action = wezterm.action.CloseCurrentPane({ confirm = true }) },
	{ key = "h", mods = "LEADER", action = wezterm.action.ActivatePaneDirection("Left") },
	{ key = "j", mods = "LEADER", action = wezterm.action.ActivatePaneDirection("Down") },
	{ key = "k", mods = "LEADER", action = wezterm.action.ActivatePaneDirection("Up") },
	{ key = "l", mods = "LEADER", action = wezterm.action.ActivatePaneDirection("Right") },
    -- stylua: ignore start
	{ key = "r", mods = "LEADER", action = action.ActivateKeyTable({ name = "resize_pane", one_shot = false }) },
	{ key = "p", mods = "LEADER", action = action.ActivateKeyTable({ name = "activate_pane", one_shot = false }) },
	-- stylua: ignore end

	-- Tabs:
	{ key = "b", mods = "LEADER", action = action.EmitEvent("toggle_tab_bar") },
	{ key = "[", mods = "LEADER", action = action.ActivateTabRelative(-1) },
	{ key = "]", mods = "LEADER", action = action.ActivateTabRelative(1) },
	{ key = "c", mods = "LEADER", action = wezterm.action.SpawnTab("CurrentPaneDomain") },
	{ key = "X", mods = "LEADER|SHIFT", action = wezterm.action.CloseCurrentTab({ confirm = true }) },
}

return M
