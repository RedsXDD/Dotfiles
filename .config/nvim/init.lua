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

-- stylua: ignore start
local has_utils, utils_or_err = pcall(require, "config.utils")
local has_icons, icons_or_err = pcall(require, "config.icons")
if not has_utils then die("Failed to load 'utils' configuration module:", utils_or_err) end
if not has_icons then die("Failed to load 'icons' configuration module:", icons_or_err) end
-- stylua: ignore end

_G.U = utils_or_err
_G.I = icons_or_err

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
local has_lazy_opts, lazy_opts = pcall(require, "config.lazy")
local has_lazyvim, lazyvim_opts = pcall(require, "config.lazyvim")
if not has_lazy or not has_lazy_opts or not has_lazyvim then
    die("Unable to query Lazy.nvim's config.")
end

lazy.setup({
    {
        "LazyVim/LazyVim",
        import = "lazyvim.plugins",
        opts = lazyvim_opts,
    },
    { import = "plugins" },
}, lazy_opts)
