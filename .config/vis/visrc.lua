require("vis")
local U = require("utils.color")
local C = require("utils.palette").get()
local set = require("utils.style").set_style

local cache_home = os.getenv("XDG_CACHE_HOME") or os.getenv("HOME") .. "/.cache"
local config_home = os.getenv("XDG_CONFIG_HOME")
    or os.getenv("HOME") .. "/.config"

local plug_path = config_home .. "/vis/plugins/vis-plug"
if not pcall(require, "plugins/vis-plug") then
    os.execute(
        'git clone --quiet https://github.com/erf/vis-plug "'
            .. plug_path
            .. '"'
    )
end

local plug = require("plugins/vis-plug")
plug.init({
    { "https://codeberg.org/muhq/vis-lspc", alias = "lspc" },
    { "https://codeberg.org/luxanna/vis-autoclose" },
    { "milhnl/vis-backspace" },
    { "Nomarian/vis-commentary" },
    { "erf/vis-cursors" },
    { "milhnl/vis-format", alias = "format" },
    { "w0x7y/vis-smartindent", alias = "smartindent" },
    { "w0x7y/vis-cmp", alias = "cmp" },
    { "w0x7y/vis-ts-highlight" },
    { "w0x7y/vis-semantic-tokens", alias = "st" },
    { "w0x7y/vis-diredit", alias = "diredit" },
    { "w0x7y/vis-gitsigns", alias = "gitsigns" },
    { "w0x7y/vis-indent-guides", alias = "guides" },
    { "w0x7y/vis-peek", alias = "peek" },
    { "w0x7y/vis-statusbar" },
    { "RedsXDD/vis-cursorshape" },
    { "erf/vis-sneak" },
    { "https://repo.or.cz/vis-toggler.git" },
    { "https://codefloe.com/mcepl/vis-yank-highlight", alias = "yank" },
    { "https://repo.or.cz/vis-surround.git", alias = "surround" },
    -- { "https://codeberg.org/muhq/vis-spellcheck" },
}, true)

local lspc = plug.plugins.lspc
local gitsigns = plug.plugins.gitsigns
local surround = plug.plugins.surround
local guides = plug.plugins.guides
local smartindent = plug.plugins.smartindent
local format = plug.plugins.format
local cmp = plug.plugins.cmp
local peek = plug.plugins.peek
local yank = plug.plugins.yank
yank.style = "fore:yellow,reverse,bold,keep_attribute"
yank.duration = 0.5

---@type "number" | "bar" | "background"
gitsigns.display = "background"
gitsigns.opacity = 0.2
gitsigns.base = C.background
gitsigns.colors = { add = C.color2, change = C.color6, removed = C.color1 }
gitsigns.blame = true
gitsigns.blame_style = set({
    fore = C.comment,
    italics = true,
    bold = true,
})

smartindent.opens.fish =
    { "^%s*if%s", "^%s*for%s", "^%s*function%s", "^%s*while%s" }
smartindent.closes.fish = { "^end$", "^else$" }

guides.char = U.is_tty and "|" or "│"
guides.style = set({ fore = C.comment, italics = true, bold = true })
guides.opacity = 0.35
guides.scan = 100

cmp.docs = true
cmp.styles.menu = set({ back = C.dim_bg })
cmp.styles.match = set({ fore = C.color5, bold = true, italics = true })
cmp.styles.selected = set({
    back = U.blend(C.background, C.foreground, 0.75),
    bold = true,
})

peek.docs = 8
peek.styles.popup = cmp.styles.menu

require("plugins/vis-colorizer")
require("plugins/vis-commentary")()
require("plugins/vis-exchange").options = {
    exchange = { " ox", " ox" },
    clear = "<C-c>",
    line = " oxx",
    style = string.format("fore:%s,reverse,bold", C.color16),
}

---@param color string<WallustPalette>
---@return string
local function paw_setmode_color(color)
    return set({
        bold = true,
        back = not U.is_tty and color or C.color8,
        fore = not U.is_tty and C.statusline or color,
    })
end

require("plugins/vis-paw").setup({
    style_normal = paw_setmode_color(C.color4),
    style_visual = paw_setmode_color(C.color5),
    style_insert = paw_setmode_color(C.color6),
    style_replace = paw_setmode_color(C.color3),
    separator_left = " ",
    separator_right = " | ",
})

surround.prefix = {
    add = { " oa", " oa" },
    change = { " or", " or" },
    delete = { " od", " od" },
}

-- Helper to find a config file, checking git root first, then falling back
format.options.on_save = true
local function find_gitroot_config(filename, fallback)
    local filepath = vis.win.file.path
    if not filepath then return fallback end

    -- Escape single quotes to prevent shell injection
    local dir = filepath:match("(.*/)") or "."
    local safe_dir = dir:gsub("'", "'\\''")
    local handle = io.popen(
        "cd '" .. safe_dir .. "' && git rev-parse --show-toplevel 2>/dev/null"
    )

    if not handle then return fallback end
    local root = handle:read("*l")
    handle:close()

    if not root then return fallback end
    local config_path = root .. "/" .. filename

    -- Check if the file actually exists
    local file = io.open(config_path, "r")
    if not file then return fallback end

    file:close()
    return config_path
end

format.formatters.c = format.stdio_formatter(function()
    local fallback = config_home .. "/vis/format/.clang-format"
    local config_path = find_gitroot_config(".clang-format", fallback)
    return "clang-format --style=file:" .. config_path
end)

format.formatters.lua = format.stdio_formatter(function()
    local fallback = config_home .. "/vis/stylua.toml"
    local config_path = find_gitroot_config("stylua.toml", fallback)
    return "stylua -f " .. config_path .. " -"
end)

vis:command_register("sh", function()
    vis:command("!" .. vis.options.shell)
    return true
end, "Spawn shell")

vis:command_register("wqa", function()
    for _ in vis:files() do
        vis:command("wq!")
    end
    return true
end, "Alias 'wqa' to 'wq'")

vis.events.subscribe(vis.events.INIT, function()
    vis:command("set theme neopywal")

    local ts_highlight_dir = cache_home .. "/vis-plug/plugins/vis-ts-highlight"
    local file = io.popen(ts_highlight_dir .. "/ts.so", "r")
    if not file then
        vis:command("!make -C " .. ts_highlight_dir)
        local file_post = io.popen(ts_highlight_dir .. "/ts.so", "r")
        if not file_post then
            vis:info("Failed to build ts.so file.")
            return
        end
        file_post:close()
    end

    if file then file:close() end
end)

vis.events.subscribe(vis.events.WIN_OPEN, function()
    vis:command("set tabwidth 4")
    vis:command("set showeof true")
    vis:command("set cursorline true")
    vis:command("set colorcolumn 80")
    vis:command("set numbers true")
    vis:command("set relativenumbers true")
    vis:command("set autoindent true")
    vis:command("set escdelay 1")
    vis:command("set ignorecase")
    vis:command("set showspaces false")
    vis:command("set showtabs false")
    vis:command("set expandtab on")

    vis:map(vis.modes.VISUAL, " y", '"+y"')
    vis:map(vis.modes.VISUAL, " p", '"+p"')
    vis:map(vis.modes.NORMAL, " p", '"+p"')
    vis:map(vis.modes.NORMAL, " n", function()
        local fpath = vis.win.file.path
        local handle = io.popen("pwd")
        local cwd = handle and handle:read("*l") or os.getenv("PWD")

        if handle then handle:close() end

        if fpath then
            fpath = fpath:match("(.*/)")
        elseif cwd then
            fpath = cwd
        else
            fpath = "."
        end

        assert(type(fpath) == "string")
        fpath = fpath:gsub("/$", "")
        vis:feedkeys(":e " .. fpath .. "/")
    end)

    vis:map(vis.modes.NORMAL, "=", function()
        local formatter = format.pick(vis.win)
        if formatter then format.apply(vis.win.file.path) end
    end)

    local diredit = plug.plugins.diredit
    vis:map(
        vis.modes.NORMAL,
        " fm",
        diredit.open_parent,
        "Open file tree in cwd of current file."
    )
    vis:map(vis.modes.NORMAL, " fM", function()
        local handle = io.popen("pwd")
        local cwd = handle and handle:read("*l") or os.getenv("PWD")
        if handle then handle:close() end
        if cwd then diredit.open(cwd) end
    end, "Open file tree in cwd.")

    vis:map(
        vis.modes.NORMAL,
        "gy",
        function() vis:command("lspc-typeDefinition") end,
        "lspc: jump to t[y]pe definition"
    )

    vis:map(
        vis.modes.NORMAL,
        "gK",
        function() vis:command("lspc-signature-help") end,
        "lspc: signature help"
    )

    -- Inspired by LazyVim.
    vis:map(
        vis.modes.NORMAL,
        "]d",
        function() vis:command("lspc-next-diagnostic") end,
        "lspc: jump to the next available diagnostic"
    )

    vis:map(
        vis.modes.NORMAL,
        "[d",
        function() vis:command("lspc-prev-diagnostic") end,
        "lspc: jump to the previous available diagnostic"
    )
end)

lspc.ls_map.lua = {
    name = "lua-language-server",
    cmd = "lua-language-server",
    settings = {
        Lua = {
            diagnostics = { globals = { "vis" } },
            telemetry = { enable = false },
        },
    },
    formatting_options = { tabSize = 2, insertSpaces = true },
}
