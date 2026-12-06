local M = {}
local U = require("utils.color")

function M.get()
    -- Import wallust colorscheme from ~/.cache/wallust/colors.lua template.
    local C = nil --[[@class WallustPalette]]
    local has_C = nil
    local xdg_cache_dir = "" .. os.getenv("XDG_CACHE_HOME")
        or os.getenv("HOME") .. "/.cache"

    has_C, C = pcall(dofile, xdg_cache_dir .. "/wallust/colors.lua")
    if U.is_tty or not has_C then
        C = {
            background = "back",
            foreground = "fore",
            cursor = "fore",
            color0 = "black",
            color1 = "red",
            color2 = "green",
            color3 = "yellow",
            color4 = "blue",
            color5 = "magenta",
            color6 = "cyan",
            color7 = "bright_white",
            color8 = "bright_black",
            color9 = "bright_red",
            color10 = "bright_green",
            color11 = "bright_yellow",
            color12 = "bright_blue",
            color13 = "bright_magenta",
            color14 = "bright_cyan",
            color15 = "bright_white",
            color16 = "yellow",
            dim_bg = "black",
            visual = "bright_magenta",
            selection = "",
            statusline = "",
            cursorline = "",
        }
    end

    C.dim_bg = U.darken(C.background, 5)
    C.selection = U.blend(C.color5, C.background, 0.2)
    C.statusline = U.blend(C.color8, C.background, 0.3)
    C.cursorline = U.blend(C.color8, C.background, 0.5)
    C.comment = U.is_tty and C.color8
        or U.blend(C.foreground, C.background, 0.5)

    return C
end

return M
