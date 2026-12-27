local is_tty = os.getenv("DISPLAY") == nil
local lexers = vis.lexers
local U = require("utils.color")
local C = require("utils.palette").get() --[[@as WallustPalette]]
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

local string_mt = getmetatable("")
string_mt.__index = string_mt.__index or {}

function string_mt.__index.bg(self, color, attrs)
    local s = "back:" .. color
    if attrs then s = s .. "," .. attrs end
    return self == "" and s or self .. "," .. s
end

function string_mt.__index.fg(self, color, attrs)
    local s = "fore:" .. color
    if attrs then s = s .. "," .. attrs end
    return self == "" and s or self .. "," .. s
end

---@return function
local function make_style(prefix)
    ---@return string
    ---@param color string
    ---@param attrs? string
    return function(color, attrs)
        local s = prefix .. color
        if attrs then s = s .. "," .. attrs end
        return s
    end
end

local bg = make_style("back:")
local fg = make_style("fore:")

local cached_styles
---@return string
---@param st string
local function retrieve_style(st)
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

local x0 = 0.0703
local delta = 0.14323333333333
---@return number
---@param factor number
local function dt(factor) return (1 - (x0 + factor * delta)) end
lexers.colors = {
    base00 = C.background, -- bg
    base01 = U.blend(C.background, C.foreground, dt(0)), -- statusline / ~ colloid_wallust grey-650
    base02 = U.blend(C.background, C.foreground, dt(1)), -- selection bg / ~ colloid_wallust grey-550
    base03 = U.blend(C.background, C.foreground, dt(2)), -- comment / ~ colloid_wallust grey-450
    base04 = U.blend(C.background, C.foreground, dt(3)), -- dark fg / colloid_wallust grey-350
    base05 = C.foreground, -- fg / colloid_wallust grey-000
    base06 = U.blend(C.foreground, "#ffffff", dt(2)), -- cursor/color7 / light fg (generally unused as light fg)
    base07 = U.blend(C.foreground, "#ffffff", dt(3)), -- color15 / light bg (generally unused as light bg)
    base08 = C.color1, -- red
    base09 = U.blend(C.color1, C.color3, 0.5), -- orange
    base0A = C.color3, -- yellow
    base0B = C.color2, -- green
    base0C = C.color6, -- cyan
    base0D = C.color4, -- blue
    base0E = C.color5, -- pink
    base0F = C.color8, -- "deprecated" / grey
}
lexers.STYLE_DEFAULT = bg(C.background):fg(C.foreground)
lexers.STYLE_NOTHING = bg(C.background)
lexers.STYLE_ATTRIBUTE = fg(C.type)
lexers.STYLE_CLASS = fg(C.storageclass, retrieve_style("types"))
lexers.STYLE_COMMENT = fg(C.comment, retrieve_style("comments"))
lexers.STYLE_CONSTANT = fg(C.constant, "italic")
lexers.STYLE_DEFINITION = fg(C.define, retrieve_style("includes"))
lexers.STYLE_ERROR = fg(C.error)
lexers.STYLE_FUNCTION = fg(C.func, retrieve_style("functions"))
lexers.FUNCTION_BUILTIN = fg(C.special)
lexers.STYLE_KEYWORD = fg(C.keyword)
lexers.STYLE_LABEL = fg(C.statement)
lexers.STYLE_NUMBER = fg(C.number)
lexers.STYLE_OPERATOR = fg(C.operator)
lexers.STYLE_REGEX = fg(C.type)
lexers.STYLE_STRING = fg(C.string)
lexers.STYLE_PREPROCESSOR = fg(C.preproc)
lexers.STYLE_TAG = fg(C.tag)
lexers.STYLE_TYPE = fg(C.type, retrieve_style("types"))
lexers.STYLE_VARIABLE = fg(C.variable, retrieve_style("variables"))
lexers.STYLE_WHITESPACE = ""
lexers.STYLE_EMBEDDED = fg(C.identifier)
lexers.STYLE_IDENTIFIER = fg(C.identifier, retrieve_style("variables"))

lexers.STYLE_HEADING = fg(C.color5)
lexers.STYLE_LINENUMBER = fg(C.comment)
lexers.STYLE_LINENUMBER_CURSOR = lexers.STYLE_LINENUMBER

lexers.STYLE_CURSOR = bg(C.foreground):fg(C.background, "keep_attribute")
lexers.STYLE_CURSOR_PRIMARY = lexers.STYLE_CURSOR
lexers.STYLE_CURSOR_LINE = bg(C.cursorline, "keep_attribute")
lexers.STYLE_COLOR_COLUMN = lexers.STYLE_CURSOR_LINE
lexers.STYLE_SELECTION =
    bg(C.selection):fg(is_tty and "black" or C.color5, "bold,keep_attribute")
lexers.STYLE_STATUS = bg(C.statusline):fg(C.foreground, "bold")
lexers.STYLE_STATUS_FOCUSED = lexers.STYLE_STATUS
lexers.STYLE_SEPARATOR = bg(C.background):fg(C.comment)
lexers.STYLE_INFO = lexers.STYLE_STATUS
lexers.STYLE_EOF = lexers.STYLE_LINENUMBER

-- Output
lexers.STYLE_FILENAME = ""
lexers.STYLE_LINE = ""
lexers.STYLE_COLUMN = ""
lexers.STYLE_MESSAGE = ""

-- Diff
lexers.STYLE_ADDITION = fg(C.diff_added)
lexers.STYLE_DELETION = fg(C.diff_removed)
lexers.STYLE_CHANGE = fg(C.diff_changed)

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
    lexers["STYLE_HEADING_H" .. i] = fg(C["rainbow" .. i])
end

-- Python
lexers.STYLE_KEYWORD_SOFT = ""

-- Taskpaper
lexers.STYLE_NOTE = ""
lexers.STYLE_TAG_EXTENDED = ""
lexers.STYLE_TAG_DAY = fg(C.identifier)
lexers.STYLE_TAG_OVERDUE = fg(C.error)
lexers.STYLE_TAG_PLAIN = ""

-- XML
lexers.STYLE_CDATA = ""

-- YAML
lexers.STYLE_ERROR_INDENT = bg(C.error)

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
    lexers["STYLE_H" .. i] = fg(C["rainbow" .. i])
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
            fg(color, "underlcurl,back:" .. keep_bg)
    end
end

local diagnostics = package.loaded["plugins/vis-diagnostics"]
if diagnostics ~= nil then
    local darkening_percentage = 0.2
    diagnostics.styles = diagnostics.styles or {}

    local msg = {}
    local diagnostics_severities = { "error", "warn", "info", "hint" }
    for i, severity in ipairs(diagnostics_severities) do
        msg[i] = is_tty and fg(C[severity], "bold,italics")
            or bg(U.blend(C[severity], C.background, darkening_percentage)):fg(
                C[severity],
                "bold,italics"
            )
    end
    diagnostics.styles.messages = msg
end

local gitsigns = package.loaded["plugins/vis-gitsigns"]
if gitsigns ~= nil then
    gitsigns.base = C.background
    gitsigns.blame_style = fg(C.comment, "bold,italics")

    gitsigns.colors = gitsigns.colors or {}
    gitsigns.colors.add = C.diff_added
    gitsigns.colors.change = C.diff_changed
    gitsigns.colors.removed = C.diff_removed
end

local guides = package.loaded["plugins/vis-indent-guides"]
if guides ~= nil then
    guides.base = C.background
    guides.style = fg(C.comment)
end

local cmp = package.loaded["plugins/vis-cmp"]
if cmp ~= nil then
    cmp.styles = cmp.styles or {}
    cmp.styles.menu = bg(C.dim_bg)
    cmp.styles.match = fg(C.color5, "bold,italics")
    cmp.styles.selected = bg(U.blend(C.background, C.foreground, 0.75), "bold")
end

local diredit = package.loaded["plugins/vis-diredit"]
if diredit ~= nil then
    diredit.styles = diredit.styles or {}
    diredit.styles.dir = fg(C.directory)
end

local exchange = package.loaded["plugins/vis-exchange"]
if exchange ~= nil then
    exchange.options = exchange.options or {}
    exchange.options.style = fg(C.warn, "bold,reverse")
end

local peek = package.loaded["plugins/vis-peek"]
if peek ~= nil then
    peek.styles = peek.styles or {}
    peek.styles.popup = bg(C.dim_bg)
end

local statusbar = package.loaded["plugins/vis-statusbar"]
if statusbar ~= nil then statusbar.inactive = bg(C.comment) end

local yank = package.loaded["plugins/vis-yank-highlight"]
if yank ~= nil then yank.style = fg(C.warn, "reverse,bold,keep_attribute") end

---@return string
---@param color string
local function paw_setmode_color(color)
    local back = not is_tty and color or C.color8
    local fore = not is_tty and "000000" or color
    return bg(back):fg(fore, "bold")
end

local paw = package.loaded["plugins/vis-paw"]
if paw ~= nil then
    paw.config = paw.config or {}
    paw.config.style_normal = paw_setmode_color(C.color4)
    paw.config.style_visual = paw_setmode_color(C.color5)
    paw.config.style_insert = paw_setmode_color(C.color6)
    paw.config.style_replace = paw_setmode_color(C.color3)
end

local ts = package.loaded["plugins/vis-ts-highlight"]
local st = package.loaded["plugins/vis-semantic-tokens"]
if not ts and not st then return end

local mapper = require("themes/neopywal.mapper")
ts.styles = mapper.get.ts(C, U, O) or {}
st.styles = mapper.get.st(C, U, O) or {}
