local wezterm = require("wezterm")
local theme = require("theme")
local tabbar = require("tabbar")
local keymaps = require("keymaps")
local config = wezterm.config_builder()

config = {
	term = "wezterm",
	font_size = 14,
	font = wezterm.font("JetBrainsMonoNerdFont"),

	warn_about_missing_glyphs = false,
	check_for_updates = false,
	disable_default_key_bindings = true,
	exit_behavior = "Close",
	window_decorations = "NONE",
	window_background_opacity = 1,
	-- window_background_opacity = 0.9,
	-- color_scheme = "Catppuccin Mocha",
	-- window_background_image = os.getenv("HOME") .. "/.cache/waybg/wall.png",

	scrollback_lines = 100000,
	enable_scroll_bar = false,

	tab_max_width = 50,
	enable_tab_bar = true,
	tab_bar_at_bottom = false,
	use_fancy_tab_bar = false,
	hide_tab_bar_if_only_one_tab = true,
	tab_and_split_indices_are_zero_based = false,

	window_padding = {
		left = 10,
		right = 10,
		top = 10,
		bottom = 10,
	},

	-- https://wezterm.org/config/keys.html#leader-key
	leader = keymaps.leader,
	keys = keymaps.keys,
	key_tables = keymaps.key_tables,
	colors = theme.colors,
	window_frame = theme.window_frame,
}
config.window_frame.font = config.font
config.window_frame.font_size = config.font_size

tabbar.setup({
	leader_icon = "󰮊 Wezterm",
	tab_style = "plain",
	prefix_style = "plain",
	add_left_prefix_padding = true,
	add_right_prefix_padding = true,
	prefix_bg_color = theme.palette.color1,
	use_fancy_tab_bar = config.use_fancy_tab_bar,
	index_from_zero = config.tab_and_split_indices_are_zero_based,
})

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

return config
