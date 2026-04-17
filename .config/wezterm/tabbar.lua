local M = {}

local T = require("theme")
local C = T.palette
local wezterm = require("wezterm")

local default_config = {
	leader_icon = " ",
	tab_style = "plain", -- Can be one of: "plain", "triangle", "circle".
	prefix_style = "plain", -- Can be one of: "plain", "triangle", "circle".
	prefix_bg_color = C.color16,
	prefix_fg_color = C.background,
	index_from_zero = false,
	use_fancy_tab_bar = false,
	add_left_prefix_padding = false,
	add_right_prefix_padding = false,
}
M.options = default_config

local function display_leader(window, _)
	local O = M.options
	local tab_theme = T.colors.tab_bar
	local left_padding, right_padding, solid_left_arrow, solid_right_arrow, leader_icon = "", "", "", "", ""

	local prefix_bg_color = O.prefix_bg_color
	local prefix_fg_color = O.prefix_fg_color

	local right_arrow_background, right_arrow_foreground =
		{ Background = { Color = tab_theme.inactive_tab.bg_color } }, { Foreground = { Color = prefix_bg_color } }
	local left_arrow_background, left_arrow_foreground = right_arrow_background, right_arrow_foreground

	-- Disable if leader is inactive is enabled (since it always looks garbage with it).
	if not window:leader_is_active() then
		goto continue
	end

	-- If leader is active, set up it's styling.
	leader_icon = " " .. O.leader_icon .. " "
	left_padding, right_padding = O.add_left_prefix_padding and " " or "", O.add_right_prefix_padding and " " or ""

	if O.prefix_style == "circle" then
		solid_left_arrow, solid_right_arrow =
			wezterm.nerdfonts.ple_left_half_circle_thick, wezterm.nerdfonts.ple_right_half_circle_thick
	elseif O.prefix_style == "triangle" then
		solid_left_arrow, solid_right_arrow =
			wezterm.nerdfonts.pl_left_hard_divider, wezterm.nerdfonts.pl_left_hard_divider

		left_arrow_background, left_arrow_foreground =
			{ Background = { Color = prefix_bg_color } }, { Foreground = { Color = tab_theme.inactive_tab.bg_color } }
	else
		-- Padding really doesn't look good on plain mode.
		left_padding, right_padding = "", ""

		local tabs = window:mux_window():tabs_with_info()
		for _, tab_info in ipairs(tabs) do
			if tab_info.is_active and tab_info.index == 0 then
				left_arrow_background = { Foreground = { Color = prefix_bg_color } }
				break
			end
		end
	end

	::continue::

	window:set_left_status(wezterm.format({
		{ Background = { Color = tab_theme.inactive_tab.bg_color } },
		{ Foreground = { Color = tab_theme.inactive_tab.bg_color } },
		{ Text = "" .. left_padding },
		left_arrow_background,
		left_arrow_foreground,
		{ Text = solid_left_arrow },
		{ Background = { Color = prefix_bg_color } },
		{ Foreground = { Color = prefix_fg_color } },
		{ Text = leader_icon },
		right_arrow_background,
		right_arrow_foreground,
		{ Text = solid_right_arrow .. right_padding },
	}))
end

local function format_tabbar(tab, _, _, _, is_hovered, max_width)
	local O = M.options
	local style = O.tab_style
	local tab_theme = T.colors.tab_bar

	local tab_title = tab.tab_index + (O.index_from_zero and 0 or 1)
		.. ": "
		.. tostring(tab.tab_title ~= "" and tab.tab_title or tab.active_pane.title)

	local tab_title_text = style == "circle" and wezterm.truncate_right(tab_title, max_width - 2)
		or wezterm.truncate_right(tab_title, max_width - 2) .. " "

	local left_icon, right_icon = "", ""

    -- stylua: ignore start
    local left_icon_active_bg = style == "triangle" and { Foreground = { Color = tab_theme.inactive_tab.bg_color } } or { Background = { Color = tab_theme.inactive_tab.bg_color } }
	local left_icon_active_fg = style == "triangle" and { Background = { Color = tab_theme.active_tab.bg_color } } or { Foreground = { Color = tab_theme.active_tab.bg_color } }
	local left_icon_hovered_bg = style == "triangle" and { Foreground = { Color = tab_theme.inactive_tab.bg_color } } or { Background = { Color = tab_theme.inactive_tab.bg_color } }
	local left_icon_hovered_fg = style == "triangle" and { Background = { Color = tab_theme.inactive_tab_hover.bg_color } } or { Foreground = { Color = tab_theme.inactive_tab_hover.bg_color } }
	-- stylua: ignore end

	if O.tab_style == "circle" then
		left_icon, right_icon =
			wezterm.nerdfonts.ple_left_half_circle_thick, wezterm.nerdfonts.ple_right_half_circle_thick
	elseif O.tab_style == "triangle" then
		right_icon, left_icon = wezterm.nerdfonts.pl_left_hard_divider, wezterm.nerdfonts.pl_left_hard_divider .. " "
	else
		tab_title_text = " " .. tab_title_text
	end

	if is_hovered then
		return {
			left_icon_hovered_bg,
			left_icon_hovered_fg,
			{ Text = left_icon },
			{ Background = { Color = tab_theme.inactive_tab_hover.bg_color } },
			{ Foreground = { Color = tab_theme.inactive_tab_hover.fg_color } },
			{ Text = tab_title_text },
			{ Background = { Color = tab_theme.inactive_tab.bg_color } },
			{ Foreground = { Color = tab_theme.inactive_tab_hover.bg_color } },
			{ Text = right_icon },
		}
	end

	if tab.is_active then
		return {
			left_icon_active_bg,
			left_icon_active_fg,
			{ Text = left_icon },
			{ Background = { Color = tab_theme.active_tab.bg_color } },
			{ Foreground = { Color = tab_theme.active_tab.fg_color } },
			{ Text = tab_title_text },
			{ Background = { Color = tab_theme.inactive_tab.bg_color } },
			{ Foreground = { Color = tab_theme.active_tab.bg_color } },
			{ Text = right_icon },
		}
	end

	-- The triangle on the left_icon needs padding right beside the tab text, and so this
	-- if block adds it back to non-selected & non-hovered windows.
	if O.tab_style == "triangle" then
		return {
			{ Background = { Color = tab_theme.inactive_tab.bg_color } },
			{ Foreground = { Color = tab_theme.inactive_tab.bg_color } },
			{ Text = left_icon },
			{ Background = { Color = tab_theme.inactive_tab.bg_color } },
			{ Foreground = { Color = tab_theme.inactive_tab.fg_color } },
			{ Text = tab_title_text },
			{ Background = { Color = tab_theme.inactive_tab.bg_color } },
			{ Foreground = { Color = tab_theme.inactive_tab.bg_color } },
			{ Text = right_icon },
		}
	end
end

local function tbl_strict_extend(default, config)
	if type(default) ~= type(config) then
		return default
	end

	if type(default) ~= "table" then
		if config ~= nil then
			return config
		else
			return default
		end
	end

	for key, _ in pairs(default) do
		default[key] = tbl_strict_extend(default[key], config[key])
	end

	return default
end

function M.setup(user_config)
	user_config = user_config or {}
	M.options = tbl_strict_extend(default_config, user_config)
	if not user_config.prefix_style then
		M.options.prefix_style = M.options.tab_style
	end

	-- Show which key table is active in the status area.
	if not M.options.use_fancy_tab_bar then
		wezterm.on("update-right-status", display_leader)
	end

	if not M.options.use_fancy_tab_bar then
		wezterm.on("format-tab-title", format_tabbar)
	end
end

return M
