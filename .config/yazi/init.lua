local xdg_cache_dir = "" .. os.getenv("XDG_CACHE_HOME") or os.getenv("HOME") .. "/.cache"
local has_C, C = pcall(dofile, xdg_cache_dir .. "/wallust/colors.lua")
if not has_C then
	C = { foreground = "white" }
end

Status:children_add(function()
	local h = cx.active.current.hovered
	if not h or ya.target_family() ~= "unix" then
		return ""
	end

	return ui.Line({
		ui.Span(ya.user_name(h.cha.uid) or tostring(h.cha.uid)):fg("magenta"),
		":",
		ui.Span(ya.group_name(h.cha.gid) or tostring(h.cha.gid)):fg("magenta"),
		" ",
	})
end, 500, Status.RIGHT)

---@diagnostic disable-next-line: undefined-field
-- require("full-border"):setup({ type = ui.Border.PLAIN })
require("recycle-bin"):setup()
require("preview-sqlite").setup()
require("preview-torrent").setup()
require("preview-git"):setup()
require("starship"):setup({
	config_file = "~/.config/yazi/starship.toml",
	count_separator = " ",
})

require("preview-font"):setup({
	text = [[ABCÇDEFGHIJKLM\nabcçdefghijklm\n123456789oO0\niIlL 8%& .,;:\n@#$-_="^<([{}])>\n== <= >= != ffi\n âéùïøçÃĒÆœ\n및개요これ直楽糸]],
	canvas_size = "1000x900",
	font_size = 65,
	bg = "#00000000",
	fg = C.foreground,
	mimes = { "font/*,application/ms-opentype" },
	urls = { "*.{otf,ttf,woff,woff2}" },
})

require("spot"):setup({
	plugins_section = { enable = true },
	metadata_section = {
		enable = true,
		hash_cmd = "xxhsum", -- other hashing commands may be slower
		hash_filesize_limit = 150, -- in MB, set 0 to disable
		relative_time = true, -- 2026-01-01 or n days ago
		time_format = "%Y-%m-%d %H:%M", -- https://www.man7.org/linux/man-pages/man3/strftime.3.html
		show_compression = "size", ---@type false|"size"|"percentage"
	},
	style = {
		section = "green",
		key = "reset",
		value = "blue",
		selected = "blue",
		colorize_metadata = true,
		height = 20,
		width = 60,
		key_length = 15,
	},
})
