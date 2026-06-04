---@diagnostic disable: undefined-global, unused-local
local bg = "{{background | red}};{{background | green}};{{background | blue}}"
local fg = "{{foreground | red}};{{foreground | green}};{{foreground | blue}}"
local color0 = "{{color0 | red}};{{color0 | green}};{{color0 | blue}}"
local color1 = "{{color1 | red}};{{color1 | green}};{{color1 | blue}}"
local color2 = "{{color2 | red}};{{color2 | green}};{{color2 | blue}}"
local color3 = "{{color3 | red}};{{color3 | green}};{{color3 | blue}}"
local color4 = "{{color4 | red}};{{color4 | green}};{{color4 | blue}}"
local color5 = "{{color5 | red}};{{color5 | green}};{{color5 | blue}}"
local color6 = "{{color6 | red}};{{color6 | green}};{{color6 | blue}}"
local color7 = "{{color7 | red}};{{color7 | green}};{{color7 | blue}}"
local color8 = "{{color8 | red}};{{color8 | green}};{{color8 | blue}}"
local color9 = "{{color9 | red}};{{color9 | green}};{{color9 | blue}}"
local color10 = "{{color10 | red}};{{color10 | green}};{{color10 | blue}}"
local color11 = "{{color11 | red}};{{color11 | green}};{{color11 | blue}}"
local color12 = "{{color12 | red}};{{color12 | green}};{{color12 | blue}}"
local color13 = "{{color13 | red}};{{color13 | green}};{{color13 | blue}}"
local color14 = "{{color14 | red}};{{color14 | green}};{{color14 | blue}}"
local color15 = "{{color15 | red}};{{color15 | green}};{{color15 | blue}}"
local color16 = "{{color3 | blend(color1) | red}};{{color3 | blend(color1) | green}};{{color3 | blend(color1) | blue}}"

theme("wallust")
    set_text("success", "$ok")
    set_text("failure", "$failed")
    set_text("nothing", "$no")
    set_text("error", "$error")
    set_text("warning", "$warning")
    set_text("build.progress_format", "[%3d%%]")
    set_text("build.progress_style", "scroll")
    set_text("interactive.prompt", "xmake>")
    set_text("interactive.prompt2", "xmake>>")
    set_text("spinner.chars", '⠋', '⠙', '⠹', '⠸', '⠼', '⠴', '⠦', '⠧', '⠇', '⠏')
    set_text("dump.default_format", "%s")
    set_text("dump.udata_format", "%s")
    set_text("dump.table_format", "%s")
    set_text("dump.anchor", "&%s")
    set_text("dump.reference", "*%s")
    set_color("success", color2)
    set_color("failure", color1)
    set_color("nothing", color1)
    set_color("error", color1)
    set_color("warning", color16)
    set_color("build.object", "")
    set_color("build.progress", color2)
    set_color("build.target", color5)
    set_color("dump.anchor", color16)
    set_color("dump.reference", color16)
    set_color("dump.default", color1)
    set_color("dump.udata", color16)
    set_color("dump.table", color8)
    set_color("dump.string", color2)
    set_color("dump.string_quote", color2)
    set_color("dump.keyword", color5)
    set_color("dump.number", color3)
    set_color("dump.function", color6)
    set_color("menu.main.task.name", color5)
    set_color("menu.option.name", color2)
    set_color("menu.usage", color4)
    set_color("interactive.prompt", color2)
    set_color("interactive.prompt2", color2)
