---@diagnostic disable-next-line: unnecessary-if
if vim.loader then vim.loader.enable() end

---@param msg string
---@param err? any
---@param stay_alive? boolean
local function die(msg, err, stay_alive)
    vim.api.nvim_echo({
        { string.format("%s\n", tostring(msg)), "ErrorMsg" },
        err and { string.format("%s\n", tostring(err)), "WarningMsg" },
        {
            string.format(
                "\nPress any key to %s...",
                stay_alive and "continue" or "exit"
            ),
            "ErrorMsg",
        },
    }, true, {})
    vim.fn.getchar()
    if not stay_alive then os.exit(1) end
end

local has_ui2, ui2 = pcall(require, "vim._core.ui2")
local ok, err, opts =
    nil, nil, {
        enable = true,
        msg = {
            ---@type 'cmd'|'msg' Default message target, either in the
            ---cmdline or in a separate ephemeral message window.
            ---@type string|table<string, 'cmd'|'msg'|'pager'> Default message target
            ---or table mapping |ui-messages| kinds and triggers to a target.
            targets = "cmd",
            timeout = 4000,
            cmd = {
                maxheight = 0.5,
            },
            dialog = {
                height = 0.5,
            },
            msg = {
                height = 0.5,
            },
            pager = {
                height = 1,
            },
        },
    }

if not has_ui2 then goto ui2_fail end
ok, err = pcall(ui2.enable, opts)
if not ok then die("Failed to enable Neovim UI2 module", err, true) end
::ui2_fail::

-- Setup lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
    local lazyrepo = "https://github.com/folke/lazy.nvim.git"
    local out = vim.fn.system({
        "git",
        "clone",
        "--filter=blob:none",
        "--branch=stable",
        lazyrepo,
        lazypath,
    })
    if vim.v.shell_error ~= 0 then die("Failed to clone lazy.nvim:", out) end
end
vim.opt.rtp:prepend(lazypath)

local has_lazy, lazy = pcall(require, "lazy")
local has_config, config = pcall(require, "config")
if not has_lazy or not has_config then
    die("Unable to query config module:", config)
end
_G.O = config --[[@as Neovim.config]]

local has_icons, icons = pcall(require, "config.icons")
if not has_icons then die("Failed to load icons module:", icons) end
_G.I = icons --[[@as Neovim.config.icons]]

lazy.setup({
    {
        "LazyVim/LazyVim",
        import = "lazyvim.plugins",
        opts = config.get.lazyvim(),
    },
    { import = "plugins" },
}, config.get.lazy())
