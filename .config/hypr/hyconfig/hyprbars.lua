if hl.plugin.hyprbars == nil then return end

local M = {}
M.button_size = 20
local Color = require("hyconfig.utils.color")
local C = Color.palette

hl.config({
    plugin = {
        hyprbars = {
            bar_blur = true,
            bar_buttons_alignment = "left",
            bar_color = C.background,
            bar_height = 30,
            bar_part_of_window = true,
            bar_precedence_over_border = true,
            bar_text_font = "JetBrainsMonoNerdFont",
            bar_text_size = M.button_size,
            col = { text = C.foreground },
            inactive_button_color = C.color8,
            on_double_click = [[hyprctl dispatch 'hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" })']],
        },
    },
})

hl.window_rule({
    name = "Unfocused hyprbar dimming",
    match = { focus = false },
    ["hyprbars:bar_color"] = C.dim_bg,
    ["hyprbars:title_color"] = C.color8,
})

hl.window_rule({
    name = "Disable hyprbar for Picture-in-Picture",
    match = { initial_title = "^([Pp]icture-in-[Pp]icture)$" },
    ["hyprbars:no_bar"] = true,
})

M.buttons = {
    {
        bg_color = C.color1,
        fg_color = C.background,
        action = "hyprctl dispatch 'hl.dsp.window.close()'",
    },
    {
        bg_color = C.color3,
        fg_color = C.background,
        action = [[hyprctl dispatch 'hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" })']],
    },
    {
        bg_color = C.color2,
        fg_color = C.background,
        action = [[hyprctl dispatch 'hl.dsp.exec_cmd("hypr_minimize")']],
    },
}

for _, button in ipairs(M.buttons) do
    button.size = M.button_size
    button.icon = button.icon or ""
    hl.plugin.hyprbars.add_button(button)
end
