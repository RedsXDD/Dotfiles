local config_home = os.getenv("XDG_CONFIG_HOME")
    or os.getenv("HOME") .. "/.config"

local plug_path = config_home .. "/vis/plugins/vis-plug"
if not pcall(require, "plugins/vis-plug") then
    os.execute(
        string.format(
            'git clone --depth 1 --quiet https://github.com/erf/vis-plug "%s"',
            plug_path
        )
    )
end

local has_plug, plug = pcall(require, "plugins/vis-plug")
assert(has_plug, "Failed to install or initialize vis-plug!")
plug.init({
    { "https://codeberg.org/muhq/vis-lspc", alias = "lspc" },
    { "https://codeberg.org/luxanna/vis-autoclose" },
    { "milhnl/vis-backspace" },
    { "Nomarian/vis-commentary" },
    { "erf/vis-cursors" },
    { "milhnl/vis-format", alias = "format" },
    { "w0x7y/vis-smartindent", alias = "smartindent" },
    { "w0x7y/vis-cmp", alias = "cmp" },
    { "w0x7y/vis-ts-highlight", alias = "treesitter" },
    { "w0x7y/vis-semantic-tokens", alias = "st" },
    { "w0x7y/vis-diredit", alias = "diredit" },
    { "w0x7y/vis-gitsigns", alias = "gitsigns" },
    -- { "w0x7y/vis-indent-guides", alias = "guides" },
    { "w0x7y/vis-peek", alias = "peek" },
    { "w0x7y/vis-statusbar", alias = "statusbar" },
    { "RedsXDD/vis-cursorshape" },
    { "https://repo.or.cz/vis-toggler.git" },
    { "https://codefloe.com/mcepl/vis-yank-highlight", alias = "yank" },
    { "https://repo.or.cz/vis-surround.git", alias = "surround" },
    { "https://repo.or.cz/vis-goto-file.git" },
    { "https://repo.or.cz/vis-quickfix.git" },
    -- { "https://codeberg.org/muhq/vis-spellcheck" },
}, true)

require("plugins/vis-mason").ensure_installed = {
    "bash-language-server",
    "emmylua_ls",
}

require("config/lspc")
require("config/diagnostics")
require("config/gitsigns")
require("config/surround")
-- require("config/guides")
require("config/smartindent")
require("config/statusbar")
require("config/cmp")
require("config/peek")
require("config/format")
require("config/paw")
require("config/exchange")
require("config/diredit")
require("config/treesitter")
require("config/tv")
require("plugins/vis-colorizer")
require("plugins/vis-sneak")
require("plugins/vis-zellij")
require("plugins/vis-backup")()
require("plugins/vis-commentary")()
require("plugins/vis-prevfiles").ignore = {
    "/tmp",
}
