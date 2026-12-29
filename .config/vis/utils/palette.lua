local M = {}
local U = require("utils.color")

--[[
        NOTE:
            base00 = blend_f(< 0 | 0) = 1
            base01 = blend_f(1)       = 0.9286
            base02 = blend_f(2)       = 0.78575714285714
            base03 = blend_f(3)       = 0.64291428571428
            base04 = blend_f(5)       = 0.50007142857142
            base05 = blend_f(6)       = 0.35722857142856
            base06 = blend_f(7)       = 0.2143857142857
            base07 = blend_f(7)       = 0.07154285714284
                     blend_f(> 7)     = 0
    ]]
---@return number
---@param factor number
local function blend_f(factor)
    if factor <= 0 then return 1 end
    if factor >= 7 then return 0 end
    factor = factor - 1

    -- Original fg target mixture from grey-650 on colloid.scss wallust template.
    local x0 = 0.0714

    -- Roughly the average blend step needed to go from one color
    -- from base16 to the next, considering the start is base00 and the end is base07
    -- and considering each "next" color is precisely the same 'blend delta diff' away
    -- from the previous color.
    local avg_delta = 0.14284285714286
    return (1 - (x0 + factor * avg_delta))
end

---@return VisConfig.palette
function M.get()
    -- Import wallust colorscheme from ~/.cache/wallust/colors.lua template.
    local C = nil
    local has_C = nil
    local xdg_cache_dir = "" .. os.getenv("XDG_CACHE_HOME")
        or os.getenv("HOME") .. "/.cache"

    has_C, C = pcall(dofile, xdg_cache_dir .. "/wallust/colors.lua")
    if U.is_tty or not has_C then
        C.background = "back"
        C.foreground = "fore"
        C.cursor = "fore"
        C.color0 = "black"
        C.color1 = "red"
        C.color2 = "green"
        C.color3 = "yellow"
        C.color4 = "blue"
        C.color5 = "magenta"
        C.color6 = "cyan"
        C.color7 = "bright_white"
        C.color8 = "bright_black"
        C.color9 = "bright_red"
        C.color10 = "bright_green"
        C.color11 = "bright_yellow"
        C.color12 = "bright_blue"
        C.color13 = "bright_magenta"
        C.color14 = "bright_cyan"
        C.color15 = "bright_white"
        C.dim_bg = "black"
        C.visual = "bright_magenta"
    end

    local base16 = {
        base00 = U.blend(C.background, C.foreground, blend_f(0)), -- bg.
        base01 = U.blend(C.background, C.foreground, blend_f(1)), -- statusline.
        base02 = U.blend(C.background, C.foreground, blend_f(2)), -- selection bg.
        base03 = U.blend(C.background, C.foreground, blend_f(3)), -- comment.
        base04 = U.blend(C.background, C.foreground, blend_f(4)), -- dark fg.
        base05 = U.blend(C.background, C.foreground, blend_f(5)), -- fg (as per base16 spec, not actually Neopywal's fg).
        base06 = U.blend(C.background, C.foreground, blend_f(6)), -- cursor / color7 / light fg (generally unused in base16 spec).
        base07 = C.foreground, -- color15 / light bg (generally unused in base16 spec).
        base08 = C.color1, -- red.
        base09 = U.blend(C.color1, C.color3, 0.5), -- orange.
        base0A = C.color3, -- yellow.
        base0B = C.color2, -- green.
        base0C = C.color6, -- cyan.
        base0D = C.color4, -- blue.
        base0E = C.color5, -- pink.
        base0F = U.blacken(U.blend(C.color5, C.color4, 0.5), 0.15), -- ("deprecated" / grey as per base16 spec, used `purple`, could've tried `brown`).
    }

    local extra_palette = {
        -- Misc:
        dim_bg = U.darken(C.background, 5),
        comment = base16.base03,
        lualine_b = U.blend(C.color8, C.background, 0.5),
        lualine_c = U.blend(C.color8, C.background, 0.3),
        statusline = U.blend(C.color8, C.background, 0.3),
        cursorline = base16.base01,
        directory = C.color4,

        -- Diffs:
        diff_added = C.color2,
        diff_changed = C.color6,
        diff_removed = C.color1,
        diff_untracked = C.color5,

        -- LSP/Diagnostics:
        error = C.color1,
        hint = C.color6,
        info = C.foreground,
        unnecessary = C.color8,
        warn = base16.base09,
        ok = C.color2,
        inlay_hints = C.color8,

        -- Variable types:
        variable = C.color4, -- (preferred) any variable.
        constant = C.color3, -- (preferred) any constant.
        string = C.foreground, -- a string constant: "this is a string".
        character = C.color3, -- a character constant: 'c', '\n'.
        number = C.color5, -- a number constant: 234, 0xff.
        boolean = C.color5, -- a boolean constant: TRUE, FALSE.
        float = C.color5, -- a floating point constant: 2.3e10.
        identifier = base16.base09, -- (preferred) any variable name.
        func = C.color2, -- function name (also: methods for classes).

        -- Statements:
        statement = C.color1, -- (preferred) any statement.
        conditional = C.color1, -- if, then, else, endif, switch, etc.
        loop = C.color1, -- for, do, while, etc.
        label = C.color1, -- case, default, etc.
        exception = C.color1, -- try, catch, throw.
        operator = C.color1, -- "sizeof", "+", "*", etc.
        keyword = C.color1, -- any other keyword.
        debug = C.color3, -- debugging statements.

        -- Preprocessors:
        preproc = C.color5, -- (preferred) generic Preprocessor.
        include = C.color5, -- preprocessor #include.
        define = C.color5, -- preprocessor #define.
        macro = C.color5, -- same as Define.
        precondit = C.color5, -- preprocessor #if, #else, #endif, etc.

        -- Type definitions:
        type = C.color6, -- (preferred) int, long, char, etc.
        structure = C.color6, -- struct, union, enum, etc.
        storageclass = C.color6, -- static, register, volatile, etc.
        typedef = C.color6, -- A typedef.

        -- Special:
        special = C.color5, -- (preferred) any special symbol.
        specialchar = C.color5, -- special character in a constant.
        tag = base16.base09, -- you can use CTRL-] on this.
        delimiter = C.foreground, -- character that needs attention.
        specialcomment = C.color8, -- special things inside a comment.
    }

    C.selection = U.blend(C.color5, C.background, 0.2)
    C.rainbow1 = C.color1
    C.rainbow2 = base16.base09
    C.rainbow3 = C.color3
    C.rainbow4 = C.color2
    C.rainbow5 = C.color6
    C.rainbow6 = C.color4
    C.base16 = base16
    for k, v in pairs(extra_palette) do
        C[k] = v
    end

    return C --[[@as VisConfig.palette]]
end

return M
