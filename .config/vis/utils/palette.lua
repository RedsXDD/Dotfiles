local M = {}
local U = require("utils.color")

--[[
    NOTE:
    base01 = dt(0) returns = 0.9297
    base02 = dt(1) returns = 0.78646666666667
    base03 = dt(2) returns = 0.64323333333334
    base04 = dt(3) returns = 0.50000000000001
             dt(5) returns = 0.21353333333335
             dt(6) returns = 0.07030000000002
             dt(< 0 or 7 -> inf) returns = 0
]]
---@return number
---@param factor number
local function dt(factor)
    if factor < 0 or factor >= 7 then return 0 end
    local x0 = 0.0703
    local delta = 0.14323333333333
    return (1 - (x0 + factor * delta))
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

    C.base16 = {
        base00 = C.background, -- bg.
        base01 = U.blend(C.background, C.foreground, dt(0)), -- statusline.
        base02 = U.blend(C.background, C.foreground, dt(1)), -- selection bg.
        base03 = U.blend(C.background, C.foreground, dt(2)), -- comment.
        base04 = U.blend(C.background, C.foreground, dt(3)), -- dark fg.
        base05 = C.foreground, -- fg.
        base06 = U.blend(C.foreground, "#ffffff", dt(2)), -- cursor / color7 / light fg (generally unused in base16 spec).
        base07 = U.blend(C.foreground, "#ffffff", dt(3)), -- color15 / light bg (generally unused in base16 spec).
        base08 = C.color1, -- red.
        base09 = U.blend(C.color1, C.color3, 0.5), -- orange.
        base0A = C.color3, -- yellow.
        base0B = C.color2, -- green.
        base0C = C.color6, -- cyan.
        base0D = C.color4, -- blue.
        base0E = C.color5, -- pink.
        base0F = C.color8, -- "deprecated" / grey.
    }

    C.selection = U.blend(C.color5, C.background, 0.2)
    C.statusline = U.blend(C.color8, C.background, 0.3)
    C.cursorline = U.blend(C.color8, C.background, 0.5)

    -- Misc:
    C.dim_bg = U.darken(C.background, 5)
    C.comment = U.is_tty and C.color8
        or U.blend(C.foreground, C.background, 0.5)
    C.cursorline = U.blend(C.background, C.foreground, 0.9)
    C.directory = C.color4

    -- Diffs:
    C.diff_added = C.color2
    C.diff_changed = C.color6
    C.diff_removed = C.color1
    C.diff_untracked = C.color5

    -- LSP/Diagnostics:
    C.error = C.color1
    C.hint = C.color6
    C.info = C.foreground
    C.unnecessary = C.color8
    C.warn = U.blend(C.color1, C.color3, 0.5)
    C.ok = C.color2
    C.inlay_hints = C.color8

    -- Variable types:
    C.variable = C.color4 -- (preferred) any variable.
    C.constant = C.color3 -- (preferred) any constant.
    C.string = C.foreground -- a string constant: "this is a string".
    C.character = C.color3 -- a character constant: 'c', '\n'.
    C.number = C.color5 -- a number constant: 234, 0xff.
    C.boolean = C.color5 -- a boolean constant: TRUE, FALSE.
    C.float = C.color5 -- a floating point constant: 2.3e10.
    C.identifier = U.blend(C.color1, C.color3, 0.5) -- (preferred) any variable name.
    C.func = C.color2 -- function name (also: methods for classes).

    -- Statements:
    C.statement = C.color1 -- (preferred) any statement.
    C.conditional = C.color1 -- if, then, else, endif, switch, etc.
    C.loop = C.color1 -- for, do, while, etc.
    C.label = C.color1 -- case, default, etc.
    C.exception = C.color1 -- try, catch, throw.
    C.operator = C.color1 -- "sizeof", "+", "*", etc.
    C.keyword = C.color1 -- any other keyword.
    C.debug = C.color3 -- debugging statements.

    -- Preprocessors:
    C.preproc = C.color5 -- (preferred) generic Preprocessor.
    C.include = C.color5 -- preprocessor #include.
    C.define = C.color5 -- preprocessor #define.
    C.macro = C.color5 -- same as Define.
    C.precondit = C.color5 -- preprocessor #if, #else, #endif, etc.

    -- Type definitions:
    C.type = C.color14 -- (preferred) int, long, char, etc.
    C.structure = C.color6 -- struct, union, enum, etc.
    C.storageclass = C.color6 -- static, register, volatile, etc.
    C.typedef = C.color6 -- A typedef.

    -- Special:
    C.special = C.color5 -- (preferred) any special symbol.
    C.specialchar = C.color5 -- special character in a constant.
    C.tag = U.blend(C.color1, C.color3, 0.5) -- you can use CTRL-] on this.
    C.delimiter = C.foreground -- character that needs attention.
    C.specialcomment = C.color8 -- special things inside a comment.

    C.rainbow1 = C.color1
    C.rainbow2 = U.blend(C.color1, C.color3, 0.5)
    C.rainbow3 = C.color3
    C.rainbow4 = C.color2
    C.rainbow5 = C.color6
    C.rainbow6 = C.color4

    return C --[[@as VisConfig.palette]]
end

return M
