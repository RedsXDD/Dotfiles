if hl.plugin.hyprbars == nil then return end
local C = require("hyconfig.utils.palette").get()

local M = {
    disabled = {
        "[Aa]lacritty",
        "[Kk]itty",
        "[Zz]ellij",
        "org.wezfurlong.[Ww]ezterm",
        "", -- LMMS ZynAddSubFX Pop-ups ha
    },
}

M.button_size = 20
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

hl.config({
    plugin = {
        hyprbars = {
            bar_blur = true,
            bar_buttons_alignment = "left",
            bar_color = C.dim_bg_active,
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
    ["hyprbars:title_color"] = C.color8,
    ["hyprbars:bar_color"] = C.dim_bg_inactive,
})

hl.window_rule({
    name = "Disable hyprbar for Picture-in-Picture",
    match = { initial_title = "^([Pp]icture-in-[Pp]icture)$" },
    ["hyprbars:no_bar"] = true,
})

for _, v in pairs(M.disabled) do
    hl.window_rule({
        name = string.format("Disable hyprbar for class: '%s'", v),
        match = { class = string.format("^(%s)$", v) },
        ["hyprbars:no_bar"] = true,
    })
end

for _, button in ipairs(M.buttons) do
    button.size = M.button_size
    button.icon = button.icon or ""
    hl.plugin.hyprbars.add_button(button)
end
