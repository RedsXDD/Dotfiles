local is_tty = os.getenv("DISPLAY") == nil
local lexers = vis.lexers
local U = require("utils.color")
local C = require("utils.palette").get() --[[@as VisConfig.palette]]
local O = {
    styles = {
        comments = { "bold", "italic" },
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

-- A background that keeps the one under it: 'default' on later vis.
-- vis 0.9 keeps only its default colors, black when it redefines the palette
local keep_bg = "default"
local vis09 = not vis.ui.style_push -- later vis keeps styles in vis.ui
if
    vis09
    and vis.options.changecolors
    and os.execute("tput ccc >/dev/null 2>&1")
then
    local tput = io.popen("tput colors 2>/dev/null")
    local colors = tput and tonumber(tput:read("l") or "")
    if tput ~= nil then tput:close() end
    if colors and colors >= 256 then keep_bg = "black" end
end

-- An unstyled sub-tag (heading.h1) takes its parent's style, as in Scintillua.
if not getmetatable(lexers) then
    setmetatable(lexers, {
        __index = function(t, k)
            local parent = type(k) == "string" and k:match("^(STYLE_.+)_[^_]+$")
            if parent then return t[parent] end
        end,
    })
end

local cached_styles
---@return string
---@param st string
local function get_style(st)
    if not cached_styles then
        cached_styles = {}
        for key, style_list in pairs(O.styles) do
            local style_parts = {}
            if type(style_list) == "table" then
                for _, style in ipairs(style_list) do
                    local s = tostring(style)
                    -- vis uses "italics", not "italic"
                    if s == "italic" then s = "italics" end
                    table.insert(style_parts, s)
                end
            end
            cached_styles[key] = #style_parts > 0
                    and table.concat(style_parts, ",")
                or ""
        end
    end
    return cached_styles[st] or ""
end

local Style = {}
Style.__index = Style
Style.__tostring = function(s) return table.concat(s, ",") end

local function new(part) return setmetatable({ part }, Style) end
local function part(prefix, color, attrs)
    local s = prefix .. color
    if attrs then s = s .. "," .. attrs end
    return s
end

function Style:bg(color, attrs)
    self[#self + 1] = part("back:", color, attrs)
    return self
end

function Style:fg(color, attrs)
    self[#self + 1] = part("fore:", color, attrs)
    return self
end

local function s(_s) return tostring(_s) end
local function bg(color, attrs) return new(part("back:", color, attrs)) end
local function fg(color, attrs) return new(part("fore:", color, attrs)) end

lexers.colors = C.base16
lexers.STYLE_DEFAULT = s(bg(C.background):fg(C.foreground))
lexers.STYLE_NOTHING = s(bg(C.background))
lexers.STYLE_ATTRIBUTE = s(fg(C.type))
lexers.STYLE_CLASS = s(fg(C.storageclass, get_style("types")))
lexers.STYLE_COMMENT = s(fg(C.comment, get_style("comments")))
lexers.STYLE_CONSTANT = s(fg(C.constant, "italic"))
lexers.STYLE_DEFINITION = s(fg(C.define, get_style("includes")))
lexers.STYLE_ERROR = s(fg(C.error))
lexers.STYLE_FUNCTION = s(fg(C.func, get_style("functions")))
lexers.FUNCTION_BUILTIN = s(fg(C.special))
lexers.STYLE_KEYWORD = s(fg(C.keyword))
lexers.STYLE_LABEL = s(fg(C.statement))
lexers.STYLE_NUMBER = s(fg(C.number))
lexers.STYLE_OPERATOR = s(fg(C.operator))
lexers.STYLE_REGEX = s(fg(C.type))
lexers.STYLE_STRING = s(fg(C.string))
lexers.STYLE_PREPROCESSOR = s(fg(C.preproc))
lexers.STYLE_TAG = s(fg(C.tag))
lexers.STYLE_TYPE = s(fg(C.type, get_style("types")))
lexers.STYLE_VARIABLE = s(fg(C.variable, get_style("variables")))
lexers.STYLE_WHITESPACE = ""
lexers.STYLE_EMBEDDED = s(fg(C.identifier))
lexers.STYLE_IDENTIFIER = s(fg(C.identifier, get_style("variables")))

lexers.STYLE_HEADING = s(fg(C.color5))
lexers.STYLE_LINENUMBER = s(fg(C.comment))
lexers.STYLE_LINENUMBER_CURSOR = lexers.STYLE_LINENUMBER

lexers.STYLE_CURSOR = s(bg(C.foreground):fg(C.background, "keep_attribute"))
lexers.STYLE_CURSOR_PRIMARY = lexers.STYLE_CURSOR
lexers.STYLE_CURSOR_LINE = s(bg(C.cursorline, "keep_attribute"))
lexers.STYLE_COLOR_COLUMN = lexers.STYLE_CURSOR_LINE
lexers.STYLE_SELECTION =
    s(bg(C.selection):fg(is_tty and "black" or C.color5, "bold,keep_attribute"))
lexers.STYLE_STATUS = s(bg(C.statusline):fg(C.foreground, "bold"))
lexers.STYLE_STATUS_FOCUSED = lexers.STYLE_STATUS
lexers.STYLE_SEPARATOR = s(bg(C.background):fg(C.comment))
lexers.STYLE_INFO = lexers.STYLE_STATUS
lexers.STYLE_EOF = lexers.STYLE_LINENUMBER

-- Output
lexers.STYLE_FILENAME = ""
lexers.STYLE_LINE = ""
lexers.STYLE_COLUMN = ""
lexers.STYLE_MESSAGE = ""

-- Diff
lexers.STYLE_ADDITION = s(fg(C.diff_added))
lexers.STYLE_DELETION = s(fg(C.diff_removed))
lexers.STYLE_CHANGE = s(fg(C.diff_changed))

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
lexers.STYLE_BOLD = "bold"
lexers.STYLE_ITALIC = "italics"
lexers.STYLE_LIST = lexers.STYLE_KEYWORD
lexers.STYLE_LINK = lexers.STYLE_KEYWORD
lexers.STYLE_REFERENCE = lexers.STYLE_KEYWORD
lexers.STYLE_CODE = lexers.STYLE_EMBEDDED
lexers.STYLE_HR = ""
for i = 1, 6 do
    lexers["STYLE_HEADING_H" .. i] = s(fg(C["rainbow" .. i]))
end

-- Python
lexers.STYLE_KEYWORD_SOFT = ""

-- Taskpaper
lexers.STYLE_NOTE = ""
lexers.STYLE_TAG_EXTENDED = ""
lexers.STYLE_TAG_DAY = s(fg(C.identifier))
lexers.STYLE_TAG_OVERDUE = s(fg(C.error))
lexers.STYLE_TAG_PLAIN = ""

-- XML
lexers.STYLE_CDATA = ""

-- YAML
lexers.STYLE_ERROR_INDENT = s(bg(C.error))

-- Antlr
lexers.STYLE_ACTION = ""

-- Clojure
lexers.STYLE_CLOJURE_KEYWORD = lexers.STYLE_TYPE
lexers.STYLE_CLOJURE_SYMBOL = lexers.STYLE_TYPE .. ",bold"

-- Gleam
lexers.STYLE_MODULE = lexers.STYLE_CONSTANT
lexers.STYLE_DISCARD = lexers.STYLE_COMMENT

-- Icon
lexers.STYLE_SPECIAL_KEYWORD = lexers.STYLE_TYPE

-- jq
lexers.STYLE_FORMAT = lexers.STYLE_CONSTANT
lexers.STYLE_SYSVAR = lexers.STYLE_CONSTANT .. ",bold"

-- Julia
lexers.STYLE_CHARACTER = lexers.STYLE_CONSTANT

-- Mediawiki
lexers.STYLE_BEHAVIOR_SWITCH = lexers.STYLE_KEYWORD

-- Moonscript
lexers.STYLE_TBL_KEY = lexers.STYLE_REGEX
lexers.STYLE_SELF_REF = lexers.STYLE_LABEL
lexers.STYLE_PROPER_IDENT = lexers.STYLE_CLASS
lexers.STYLE_FNDEF = lexers.STYLE_PREPROCESSOR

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
lexers.STYLE_IMAGE = "fore:green"
lexers.STYLE_STRIKE = "italics"
lexers.STYLE_TAGGED = lexers.STYLE_EMBEDDED
lexers.STYLE_TAGGED_AREA = lexers.STYLE_EMBEDDED
lexers.STYLE_TABLE_SEP = "fore:green"
lexers.STYLE_HEADER_CELL_CONTENT = "fore:green"
for i = 1, 5 do
    lexers["STYLE_H" .. i] = s(fg(C["rainbow" .. i]))
end

local lspc = package.loaded["plugins/vis-lspc"]
if lspc ~= nil then
    for severity, color in pairs({
        error = C.error,
        warning = C.warn,
        information = C.info,
        hint = C.hint,
    }) do
        lspc.diagnostic_styles = lspc.diagnostic_styles or {}
        lspc.diagnostic_styles[severity] =
            s(bg(keep_bg):fg(color, "underlcurl"))
    end
end

local diagnostics = package.loaded["plugins/vis-diagnostics"]
if diagnostics ~= nil then
    local darkening_percentage = 0.2
    diagnostics.styles = diagnostics.styles or {}

    local msg = {}
    local diagnostics_severities = { "error", "warn", "info", "hint" }
    for i, severity in ipairs(diagnostics_severities) do
        msg[i] = is_tty and s(fg(C[severity], "bold,italics"))
            or s(
                bg(U.blend(C[severity], C.background, darkening_percentage)):fg(
                    C[severity],
                    "bold,italics"
                )
            )
    end
    diagnostics.styles.messages = msg
end

local gitsigns = package.loaded["plugins/vis-gitsigns"]
if gitsigns ~= nil then
    gitsigns.base = C.background
    gitsigns.blame_style = s(fg(C.comment, "bold,italics"))
    gitsigns.colors = gitsigns.colors or {}
    gitsigns.colors.add = C.diff_added
    gitsigns.colors.change = C.diff_changed
    gitsigns.colors.removed = C.diff_removed
end

local guides = package.loaded["plugins/vis-indent-guides"]
if guides ~= nil then
    guides.base = C.background
    guides.style = s(fg(C.comment))
end

local cmp = package.loaded["plugins/vis-cmp"]
if cmp ~= nil then
    cmp.styles = cmp.styles or {}
    cmp.styles.menu = s(bg(C.dim_bg))
    cmp.styles.match = s(fg(C.color5, "bold,italics"))
    cmp.styles.selected =
        s(bg(U.blend(C.background, C.foreground, 0.75), "bold"))
end

local diredit = package.loaded["plugins/vis-diredit"]
if diredit ~= nil then
    diredit.styles = diredit.styles or {}
    diredit.styles.dir = s(fg(C.directory))
end

local exchange = package.loaded["plugins/vis-exchange"]
if exchange ~= nil then
    exchange.options = exchange.options or {}
    exchange.options.style = s(fg(C.warn, "bold,reverse"))
end

local peek = package.loaded["plugins/vis-peek"]
if peek ~= nil then
    peek.styles = peek.styles or {}
    peek.styles.popup = s(bg(C.dim_bg))
end

local statusbar = package.loaded["plugins/vis-statusbar"]
if statusbar ~= nil then statusbar.inactive = s(bg(C.statusline)) end

local yank = package.loaded["plugins/vis-yank-highlight"]
if yank ~= nil then
    yank.style = s(fg(C.warn, "reverse,bold,keep_attribute"))
end

---@return string
---@param color string
local function paw_setmode_color(color)
    local back = not is_tty and color or C.color8
    local fore = not is_tty and "#000001" or color
    return s(bg(back):fg(fore, "bold"))
end

local paw = package.loaded["plugins/vis-paw"]
if paw ~= nil then
    paw.config = paw.config or {}
    paw.config.style_normal = paw_setmode_color(C.color4)
    paw.config.style_visual = paw_setmode_color(C.color5)
    paw.config.style_insert = paw_setmode_color(C.color6)
    paw.config.style_replace = paw_setmode_color(C.color3)
end

local mapper = require("themes/neopywal.mapper")
local ts = package.loaded["plugins/vis-ts-highlight"]
local st = package.loaded["plugins/vis-semantic-tokens"]
if ts ~= nil then ts.styles = mapper.get.ts(C, U, O) or {} end
if st ~= nil then st.styles = mapper.get.st(C, U, O) or {} end
