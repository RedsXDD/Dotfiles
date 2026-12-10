-- vim:fileencoding=utf-8:foldmethod=marker

local M = {}
-- local U = require("utils.color")
local C = require("utils.palette").get()

local O = {
    styles = {
        comments = { "italics" },
        conditionals = { "italics" },
        loops = {},
        functions = {},
        keywords = {},
        includes = { "italics" },
        strings = {},
        variables = { "italics" },
        numbers = {},
        booleans = {},
        types = { "italics" },
        operators = {},
    },
}

function M.get()
    return {
        -- Variable types:
        Variable = { fore = C.variable, styles = O.styles.variables or {} }, -- (preferred) any variable.
        Constant = { fore = C.constant, styles = { "italics" } }, -- (preferred) any constant
        String = { fore = C.string, styles = O.styles.strings or {} }, -- a string constant: "this is a string"
        Character = { fore = C.character }, -- a character constant: 'c', '\n'
        Number = { fore = C.number, styles = O.styles.numbers or {} }, -- a number constant: 234, 0xff
        Boolean = { fore = C.boolean, styles = O.styles.booleans or {} }, -- a boolean constant: TRUE, FALSE
        Float = { fore = C.float }, -- a floating point constant: 2.3e10
        Identifier = { fore = C.identifier, styles = O.styles.variables or {} }, -- (preferred) any variable name
        Function = { fore = C.func, styles = O.styles.functions or {} }, -- function name (also: methods for classes)

        -- Statements:
        Statement = { fore = C.statement }, -- (preferred) any statement
        Conditional = {
            fore = C.conditional,
            styles = O.styles.conditionals or {},
        }, -- if, then, else, endif, switch, etc.
        Repeat = { fore = C.loop, styles = O.styles.loops or {} }, -- for, do, while, etc.
        Label = { link = "Statement" }, -- case, default, etc.
        Exception = { fore = C.exception, styles = O.styles.keywords or {} }, -- try, catch, throw
        Operator = { fore = C.operator, styles = O.styles.operators or {} }, -- "sizeof", "+", "*", etc.
        Keyword = { fore = C.keyword, styles = O.styles.keywords or {} }, -- any other keyword
        Debug = { fore = C.debug }, -- debugging statements.

        -- Preprocessors:
        PreProc = { fore = C.preproc }, -- (preferred) generic Preprocessor
        Include = { fore = C.include, styles = O.styles.includes or {} }, -- preprocessor #include
        Define = { link = "PreProc" }, -- preprocessor #define
        Macro = { link = "PreProc" }, -- same as Define
        PreCondit = { link = "PreProc" }, -- preprocessor #if, #else, #endif, etc.

        -- Type definitions:
        Type = { fore = C.type, styles = O.styles.types or {} }, -- (preferred) int, long, char, etc.
        Structure = { link = "Type" }, -- struct, union, enum, etc.
        StorageClass = { link = "Type" }, -- static, register, volatile, etc.
        Typedef = { link = "Type" }, -- A typedef

        -- Special:
        Special = { fore = C.special }, -- (preferred) any special symbol
        SpecialChar = { fore = C.specialchar }, -- special character in a constant
        Tag = { fore = C.tag }, -- you can use CTRL-] on this
        Delimiter = { fore = C.delimiter }, -- character that needs attention
        SpecialComment = { fore = C.specialcomment, styles = { "italics" } }, -- special things inside a comment

        -- Text styles:
        Underlined = { styles = { "underlined" } }, -- (preferred) text that stands out, HTML links
        Bold = { styles = { "bold" } }, -- (preferred) any bold text
        Italic = { styles = { "italics" } }, -- (preferred) any italic text
        Strikethrough = { styles = { "strikethrough" } }, -- (preferred) any strikethrough text

        -- Misc:
        Ignore = { fore = C.color8 }, -- (preferred) left blank, hidden |hl-Ignore|
        Error = { fore = C.error }, -- (preferred) any erroneous construct
        Todo = { fore = C.color4, styles = { "bold", "italics" } }, -- (preferred) anything that needs extra attention; mostly the keywords TODO FIXME and XXX
        URLlink = { fore = C.color4, styles = { "italics", "underlined" } }, -- (preferred) urls, links and emails

        -- Rainbow
        rainbow1 = { fore = C.rainbow1 },
        rainbow2 = { fore = C.rainbow2 },
        rainbow3 = { fore = C.rainbow3 },
        rainbow4 = { fore = C.rainbow4 },
        rainbow5 = { fore = C.rainbow5 },
        rainbow6 = { fore = C.rainbow6 },
    }
end

return M
