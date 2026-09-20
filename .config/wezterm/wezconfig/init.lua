local wezterm = require("wezterm")
local C = require("wezconfig.utils.palette").get()
local M = {
    bg_image = false,
    transparent_bg = false,
    transparency = 0.95,
}

---@param config Config
function M.setup(config)
    config.term = "wezterm"
    -- config.default_domain = "unix"
    config.default_workspace = "default"
    config.check_for_updates = false
    config.automatically_reload_config = true
    config.enable_scroll_bar = false
    config.exit_behavior = "Close"
    config.font = wezterm.font("JetBrainsMonoNerdFont", { weight = "Bold" })
    config.font_size = 14
    config.scrollback_lines = 100000
    config.warn_about_missing_glyphs = false
    config.window_frame = config.window_frame or {}
    config.window_frame.font = config.font
    config.window_frame.font_size = config.font_size
    config.window_background_opacity = M.transparent_bg and M.transparency or 1

    require("wezconfig.utils.tabline").setup(config)
    config.enable_tab_bar = true
    config.hide_tab_bar_if_only_one_tab = true
    config.show_new_tab_button_in_tab_bar = true
    config.tab_and_split_indices_are_zero_based = false
    config.tab_bar_at_bottom = false
    config.use_fancy_tab_bar = false
    config.window_decorations = "NONE"
    -- config.window_padding = {
    --     left = 10,
    --     bottom = 10,
    --     top = 10,
    --     right = 10,
    -- }

    if not M.bg_image then return end
    config.background = {
        {
            width = "100%",
            height = "100%",
            source = {
                File = os.getenv("HOME") .. "/.cache/waybg/wall.png",
            },
            hsb = {
                saturation = 1.02,
                brightness = 0.25,
            },
        },
        {
            width = "100%",
            height = "100%",
            opacity = 0.55,
            source = {
                Color = C.background,
            },
        },
    }
end

return M
