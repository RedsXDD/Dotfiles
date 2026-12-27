require("vis")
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
    { "w0x7y/vis-semantic-tokens", alias = "st" },
    { "w0x7y/vis-ts-highlight", alias = "treesitter" },
    { "w0x7y/vis-diredit", alias = "diredit" },
    { "w0x7y/vis-gitsigns", alias = "gitsigns" },
    { "w0x7y/vis-indent-guides", alias = "guides" },
    { "w0x7y/vis-peek", alias = "peek" },
    { "w0x7y/vis-statusbar", alias = "statusbar" },
    { "RedsXDD/vis-cursorshape" },
    { "erf/vis-sneak" },
    { "https://repo.or.cz/vis-toggler.git" },
    { "https://codefloe.com/mcepl/vis-yank-highlight", alias = "yank" },
    { "https://repo.or.cz/vis-surround.git", alias = "surround" },
    { "https://repo.or.cz/vis-goto-file.git" },
    -- { "https://codeberg.org/muhq/vis-spellcheck" },
}, true)

require("config/lspc")
require("config/diagnostics")
require("config/gitsigns")
require("config/surround")
require("config/guides")
require("config/smartindent")
require("config/statusbar")
require("config/cmp")
require("config/peek")
require("config/yank")
require("config/format")
require("config/paw")
require("config/exchange")
require("config/diredit")
require("config/treesitter")
require("plugins/vis-colorizer")
require("plugins/vis-commentary")()

vis:command_register("sh", function()
    vis:command("!" .. vis.options.shell)
    return true
end, "Spawn shell")

vis:command_register("wa", function()
    for _ in vis:files() do
        vis:command("w!")
    end
    return true
end, "Save all files")

vis:command_register("wqa", function()
    vis:command("wa")
    vis:command("qa!")
    return true
end, "Save all files with and quit afterwards")

vis:command_register("lua", function(arg)
    local fn, err = load(table.concat(arg))
    if not fn then
        vis:message("Could not evaluate string: " .. err)
        return
    end
    fn()
end, "Evaluate a piece of Lua code")

vis.events.subscribe(vis.events.INIT, function()
    vis.ui.layout = vis.ui.layouts.VERTICAL
    vis:command("set theme neopywal")
    vis:command("set ignorecase true")
    vis:command("set shell /bin/sh")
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
end)
