local lexers = vis.lexers
local U = require("utils.color")
local C = require("utils.palette").get()
local set = require("utils.style").set_style

local colors = {
    base00 = C.background, -- bg
    base01 = C.foreground, -- fg
    base02 = C.color1, -- red
    base03 = C.color4, -- blue
    base04 = C.color2, -- green
    base05 = C.color6, -- cyan
    base06 = C.color5, -- magenta
    base07 = C.color3, -- yellow
    base08 = C.color8, -- gray
    base09 = C.color16, -- orange (maybe).
    base0A = C.color5,
    base0B = C.foreground,
    base0C = C.color6,
    base0D = C.color2,
    base0E = C.color5,
    base0F = C.color3,
}

lexers.colors = colors
lexers.STYLE_DEFAULT = set({ back = C.background, fore = C.foreground })
lexers.STYLE_NOTHING = set({ back = C.background })
lexers.STYLE_ATTRIBUTE = set({ fore = C.type })
lexers.STYLE_CLASS = set({ fore = C.storageclass, bold = true })
lexers.STYLE_COMMENT = set({ fore = C.comment, italics = true, bold = true })
lexers.STYLE_CONSTANT = set({ fore = C.constant, bold = true })
lexers.STYLE_DEFINITION = set({ fore = C.define })
lexers.STYLE_ERROR = set({ fore = C.error, italics = true })
lexers.STYLE_FUNCTION = set({ fore = C.func, italics = true })
lexers.FUNCTION_BUILTIN = set({ fore = C.special, italics = true })
lexers.STYLE_KEYWORD = set({ fore = C.keyword })
lexers.STYLE_LABEL = set({ fore = C.statement })
lexers.STYLE_NUMBER = set({ fore = C.number })
lexers.STYLE_OPERATOR = set({ fore = C.operator })
lexers.STYLE_REGEX = set({ fore = C.type })
lexers.STYLE_STRING = set({ fore = C.string })
lexers.STYLE_PREPROCESSOR = set({ fore = C.preproc, italics = true })
lexers.STYLE_TAG = set({ fore = C.tag })
lexers.STYLE_TYPE = set({ fore = C.type, italics = true })
lexers.STYLE_VARIABLE = set({ fore = C.variable })
lexers.STYLE_WHITESPACE = ""
lexers.STYLE_EMBEDDED = set({ fore = C.color16 })
lexers.STYLE_IDENTIFIER = lexers.STYLE_VARIABLE

lexers.STYLE_HEADING = set({ fore = C.color5 })
lexers.STYLE_LINENUMBER = set({ fore = C.comment })
lexers.STYLE_LINENUMBER_CURSOR = lexers.STYLE_LINENUMBER
lexers.STYLE_CURSOR =
    set({ back = C.foreground, fore = C.background, keep_attribute = true })
lexers.STYLE_CURSOR_PRIMARY = lexers.STYLE_CURSOR
lexers.STYLE_CURSOR_LINE = set({ back = C.cursorline, keep_attribute = true })
lexers.STYLE_COLOR_COLUMN = lexers.STYLE_CURSOR_LINE
lexers.STYLE_SELECTION = set({
    back = C.selection,
    fore = U.is_tty and "black" or C.color5,
    bold = true,
    keep_attribute = true,
})
lexers.STYLE_STATUS =
    set({ back = C.statusline, fore = C.foreground, bold = true })
lexers.STYLE_STATUS_FOCUSED = lexers.STYLE_STATUS
lexers.STYLE_SEPARATOR = set({ back = C.background, fore = C.comment })
lexers.STYLE_INFO = lexers.STYLE_STATUS
lexers.STYLE_EOF = lexers.STYLE_LINENUMBER

-- Output
lexers.STYE_FILENAME = ""
lexers.STYLE_LINE = ""
lexers.STYLE_COLUMN = ""
lexers.STYLE_MESSAGE = ""

-- Diff
lexers.STYLE_ADDITION = set({ fore = C.diff_added })
lexers.STYLE_DELETION = set({ fore = C.diff_removed })
lexers.STYLE_CHANGE = set({ fore = C.diff_changed })

-- CSS
lexers.STYLE_PROPERTY = lexers.STYLE_ATTRIBUTE
lexers.STYLE_PSEUDOCLASS = ""
lexers.STYLE_PSEUDOELEMENT = ""

-- HTML
lexers.STYLE_TAG_UNKNOWN = lexers.STYLE_TAG .. ",italics"
lexers.STYLE_TAG_SINGLE = lexers.STYLE_TAG
lexers.STYLE_TAG_DOCTYPE = lexers.STYLE_TAG .. ",bold"
lexers.STYLE_ATTRIBUTE_UNKNOWN = lexers.STYLE_ATTRIBUTE .. ",italics"

-- Latex, TeX, and Texinfo
lexers.STYLE_COMMAND = lexers.STYLE_KEYWORD
lexers.STYLE_COMMAND_SECTION = lexers.STYLE_CLASS
lexers.STYLE_ENVIRONMENT = lexers.STYLE_TYPE
lexers.STYLE_ENVIRONMENT_MATH = lexers.STYLE_NUMBER

-- Makefile
lexers.STYLE_TARGET = ""

-- Markdown
lexers.STYLE_HR = ""
for i = 1, 6 do
    lexers["STYLE_HEADING_H" .. i] = lexers.STYLE_HEADING
end
lexers.STYLE_BOLD = "bold"
lexers.STYLE_ITALIC = "italics"
lexers.STYLE_LIST = lexers.STYLE_KEYWORD
lexers.STYLE_LINK = lexers.STYLE_KEYWORD
lexers.STYLE_REFERENCE = lexers.STYLE_KEYWORD
lexers.STYLE_CODE = lexers.STYLE_EMBEDDED

-- Output
lexers.STYE_FILENAME = ""
lexers.STYLE_LINE = ""
lexers.STYLE_COLUMN = ""
lexers.STYLE_MESSAGE = ""

-- Python
lexers.STYLE_KEYWORD_SOFT = ""

-- Taskpaper
lexers.STYLE_NOTE = ""
lexers.STYLE_TAG_EXTENDED = ""
lexers.STYLE_TAG_DAY = "fore:yellow"
lexers.STYLE_TAG_OVERDUE = "fore:red"
lexers.STYLE_TAG_PLAIN = ""

-- XML
lexers.STYLE_CDATA = ""

-- YAML
lexers.STYLE_ERROR_INDENT = "back:red"

-- The following are temporary styles until their legacy lexers are migrated.

-- Antlr
lexers.STYLE_ACTION = ""

-- Clojure
lexers.STYLE_CLOJURE_KEYWORD = lexers.STYLE_TYPE
lexers.STYLE_CLOJURE_SYMBOL = lexers.STYLE_TYPE .. ",bold"

-- Crystal
--lexers.STYLE_SYMBOL = lexers.STYLE_STRING

-- Gleam
lexers.STYLE_MODULE = lexers.STYLE_CONSTANT
lexers.STYLE_DISCARD = lexers.STYLE_COMMENT

-- Icon
lexers.STYLE_SPECIAL_KEYWORD = lexers.STYLE_TYPE

-- jq
lexers.STYLE_FORMAT = lexers.STYLE_CONSTANT
lexers.STYLE_SYSVAR = lexers.STYLE_CONSTANT .. ",bold"

-- Julia
-- lexers.STYLE_SYMBOL = lexers.STYLE_STRING
lexers.STYLE_CHARACTER = lexers.STYLE_CONSTANT

-- Mediawiki
lexers.STYLE_BEHAVIOR_SWITCH = lexers.STYLE_KEYWORD

-- Moonscript
lexers.STYLE_TBL_KEY = lexers.STYLE_REGEX
lexers.STYLE_SELF_REF = lexers.STYLE_LABEL
lexers.STYLE_PROPER_IDENT = lexers.STYLE_CLASS
lexers.STYLE_FNDEF = lexers.STYLE_PREPROCESSOR
-- lexers.STYLE_SYMBOL = lexers.STYLE_EMBEDDED

-- reST
lexers.STYLE_LITERAL_BLOCK = lexers.STYLE_EMBEDDED
lexers.STYLE_FOOTNOTE_BLOCK = lexers.STYLE_LABEL
lexers.STYLE_CITATION_BLOCK = lexers.STYLE_LABEL
lexers.STYLE_LINK_BLOCK = lexers.STYLE_LABEL
lexers.STYLE_CODE_BLOCK = lexers.STYLE_CODE
lexers.STYLE_DIRECTIVE = lexers.STYLE_KEYWORD
lexers.STYLE_SPHINX_DIRECTIVE = lexers.STYLE_KEYWORD
lexers.STYLE_UNKNOWN_DIRECTIVE = lexers.STYLE_KEYWORD
lexers.STYLE_SUBSTITUTION = lexers.STYLE_VARIABLE
lexers.STYLE_INLINE_LITERAL = lexers.STYLE_EMBEDDED
lexers.STYLE_ROLE = lexers.STYLE_CLASS
lexers.STYLE_INTERPRETED = lexers.STYLE_STRING

-- txt2tags
lexers.STYLE_LINE = "bold"
for i = 1, 5 do
    lexers["STYLE_H" .. i] = lexers.STYLE_HEADING
end
lexers.STYLE_IMAGE = "fore:green"
lexers.STYLE_STRIKE = "italics"
lexers.STYLE_TAGGED = lexers.STYLE_EMBEDDED
lexers.STYLE_TAGGED_AREA = lexers.STYLE_EMBEDDED
lexers.STYLE_TABLE_SEP = "fore:green"
lexers.STYLE_HEADER_CELL_CONTENT = "fore:green"
