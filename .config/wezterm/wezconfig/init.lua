local wezterm = require("wezterm")

---@class Wezconfig.options
local M = {
    options = {
        leader_key = "B",
        transparency = 0.95,
        bg_image = false,
        transparent_bg = false,
        enabled_auto_restoration = false,
    },
}
_G.Wezconfig = M.options
local C = require("wezconfig.utils.palette").get()

---@param config Config
function M.setup(config)
    ---@class Config
    config = config or {}
    config.term = "wezterm"
    config.default_domain = "local"
    config.default_workspace = "default"
    config.check_for_updates = false
    config.automatically_reload_config = false
    config.enable_scroll_bar = false
    config.exit_behavior = "Close"
    config.font_size = 13
    config.scrollback_lines = 100000
    config.warn_about_missing_glyphs = false
    config.window_frame = config.window_frame or {}
    config.window_frame.font = config.font
    config.window_frame.font_size = config.font_size
    config.window_background_opacity = Wezconfig.transparent_bg
            and Wezconfig.transparency
        or 1

    config.font = wezterm.font_with_fallback({
        { family = "JetBrainsMonoNerdFont", weight = "Regular" },
        { family = "IosevkaTermNerdFont", weight = "Regular" },
        { family = "CaskaydiaMonoNerdFont", weight = "Regular" },
    })

    if config.default_domain == "unix" then
        config.default_gui_startup_args = { "connect", "unix" }
    end

    if not Wezconfig.bg_image then return end
    config.background = {
        {
            width = "100%",
            height = "100%",
            source = {
                File = os.getenv("HOME") .. "/.cache/postbg/wall.png",
            },
            hsb = {
                saturation = 1.02,
                brightness = 0.25,
            },
        },
        {
            width = "100%",
            height = "100%",
            opacity = Wezconfig.transparency,
            source = {
                Color = C.background,
            },
        },
    }
end

setmetatable(Wezconfig, {
    __index = function(k)
        if k == "dim_bg" then return not Wezconfig.transparent_bg end
    end,
})

return M
