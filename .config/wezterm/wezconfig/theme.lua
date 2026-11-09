local M = {}
local U = require("wezconfig.utils.color")
local C = require("wezconfig.utils.palette").get()

---@param config Config
function M.setup(config)
    config.command_palette_bg_color = C.background
    config.command_palette_fg_color = C.foreground
    config.char_select_bg_color = C.background
    config.char_select_fg_color = C.foreground
    config.colors = {
        background = C.background,
        foreground = C.foreground,

        cursor_bg = C.foreground,
        cursor_fg = C.background,
        cursor_border = C.foreground,
        compose_cursor = C.color16,

        selection_bg = C.dim_bg,
        selection_fg = C.color5,

        split = C.color8,
        scrollbar_thumb = C.color8,

        copy_mode_active_highlight_bg = { Color = C.dim_bg },
        copy_mode_active_highlight_fg = { Color = C.color2 },
        copy_mode_inactive_highlight_bg = { Color = C.dim_bg },
        copy_mode_inactive_highlight_fg = { Color = C.color16 },

        quick_select_match_fg = { Color = C.color8 },
        quick_select_match_bg = { Color = C.background },
        quick_select_label_fg = { Color = C.color5 },
        quick_select_label_bg = {
            Color = U.blend(C.foreground, C.background, 0.2),
        },

        indexed = { [16] = C.color16 },
        ansi = {
            C.color0,
            C.color1,
            C.color2,
            C.color3,
            C.color4,
            C.color5,
            C.color6,
            C.color7,
        },

        brights = {
            C.color8,
            C.color9,
            C.color10,
            C.color11,
            C.color12,
            C.color13,
            C.color14,
            C.color15,
        },

        tab_bar = {
            background = C.dim_bg,
            inactive_tab_edge = C.dim_bg,
            active_tab = {
                bg_color = C.lualine_c,
                fg_color = C.foreground,
                intensity = "Bold",
            },
            inactive_tab = {
                bg_color = C.dim_bg,
                fg_color = C.color8,
            },
            inactive_tab_hover = {
                bg_color = C.dim_bg,
                fg_color = C.color5,
            },
            new_tab = {
                bg_color = C.dim_bg,
                fg_color = C.foreground,
            },
            new_tab_hover = {
                bg_color = C.color2,
                fg_color = C.background,
            },
        },
    }

    config.window_frame = {
        active_titlebar_bg = config.colors.tab_bar.inactive_tab.bg_color,
        active_titlebar_fg = config.colors.tab_bar.inactive_tab.fg_color,
        inactive_titlebar_bg = config.colors.tab_bar.inactive_tab.bg_color,
        inactive_titlebar_fg = config.colors.tab_bar.inactive_tab.fg_color,
    }
end

return M
