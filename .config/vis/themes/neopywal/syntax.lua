local M = {}
local O = {
    styles = {
        comments = { "italic" },
        conditionals = { "italic" },
        loops = {},
        functions = {},
        keywords = {},
        includes = { "italic" },
        strings = {},
        variables = { "italic" },
        numbers = {},
        booleans = {},
        types = { "italic" },
        operators = {},
    },
}

---@return VisConfigAlias.basic_module.get
function M.get(C, _U)
    -- These groups are not listed as default vim groups, but they are defacto standard group names for syntax highlighting.
    return {
        -- Variable types:
        Variable = { fg = C.variable, styles = O.styles.variables or {} }, -- (preferred) any variable.
        Constant = { fg = C.constant, styles = { "italic" } }, -- (preferred) any constant
        String = { fg = C.string, styles = O.styles.strings or {} }, -- a string constant: "this is a string"
        Character = { fg = C.character }, -- a character constant: 'c', '\n'
        Number = { fg = C.number, styles = O.styles.numbers or {} }, -- a number constant: 234, 0xff
        Boolean = { fg = C.boolean, styles = O.styles.booleans or {} }, -- a boolean constant: TRUE, FALSE
        Float = { fg = C.float }, -- a floating point constant: 2.3e10
        Identifier = { fg = C.identifier, styles = O.styles.variables or {} }, -- (preferred) any variable name
        Function = { fg = C.func, styles = O.styles.functions or {} }, -- function name (also: methods for classes)

        -- Statements:
        Statement = { fg = C.statement }, -- (preferred) any statement
        Conditional = {
            fg = C.conditional,
            styles = O.styles.conditionals or {},
        }, -- if, then, else, endif, switch, etc.
        Repeat = { fg = C.loop, styles = O.styles.loops or {} }, -- for, do, while, etc.
        Label = { link = "Statement" }, -- case, default, etc.
        Exception = { fg = C.exception, styles = O.styles.keywords or {} }, -- try, catch, throw
        Operator = { fg = C.operator, styles = O.styles.operators or {} }, -- "sizeof", "+", "*", etc.
        Keyword = { fg = C.keyword, styles = O.styles.keywords or {} }, -- any other keyword
        Debug = { fg = C.debug }, -- debugging statements.

        -- Preprocessors:
        PreProc = { fg = C.preproc }, -- (preferred) generic Preprocessor
        Include = { fg = C.include, styles = O.styles.includes or {} }, -- preprocessor #include
        Define = { link = "PreProc" }, -- preprocessor #define
        Macro = { link = "PreProc" }, -- same as Define
        PreCondit = { link = "PreProc" }, -- preprocessor #if, #else, #endif, etc.

        -- Type definitions:
        Type = { fg = C.type, styles = O.styles.types or {} }, -- (preferred) int, long, char, etc.
        Structure = { link = "Type" }, -- struct, union, enum, etc.
        StorageClass = { link = "Type" }, -- static, register, volatile, etc.
        Typedef = { link = "Type" }, -- A typedef

        -- Special:
        Special = { fg = C.special }, -- (preferred) any special symbol
        SpecialChar = { fg = C.specialchar }, -- special character in a constant
        Tag = { fg = C.tag }, -- you can use CTRL-] on this
        Delimiter = { fg = C.delimiter }, -- character that needs attention
        SpecialComment = { fg = C.specialcomment, styles = { "italic" } }, -- special things inside a comment

        -- Text styles:
        Underlined = { styles = { "underline" } }, -- (preferred) text that stands out, HTML links
        Bold = { styles = { "bold" } }, -- (preferred) any bold text
        Italic = { styles = { "italic" } }, -- (preferred) any italic text
        Strikethrough = { styles = { "strikethrough" } }, -- (preferred) any strikethrough text

        -- Misc:
        Ignore = { fg = C.color8 }, -- (preferred) left blank, hidden |hl-Ignore|
        Error = { fg = C.error }, -- (preferred) any erroneous construct
        Todo = { fg = C.color4, styles = { "bold", "italic" } }, -- (preferred) anything that needs extra attention; mostly the keywords TODO FIXME and XXX
        URLlink = { fg = C.color4, styles = { "italic", "underline" } }, -- (preferred) urls, links and emails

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
