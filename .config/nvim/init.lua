-- ----------------------------------------------- --

-- ██╗███╗   ██╗██╗████████╗██╗     ██╗   ██╗ █████╗
-- ██║████╗  ██║██║╚══██╔══╝██║     ██║   ██║██╔══██╗
-- ██║██╔██╗ ██║██║   ██║   ██║     ██║   ██║███████║
-- ██║██║╚██╗██║██║   ██║   ██║     ██║   ██║██╔══██║
-- ██║██║ ╚████║██║   ██║██╗███████╗╚██████╔╝██║  ██║
-- ╚═╝╚═╝  ╚═══╝╚═╝   ╚═╝╚═╝╚══════╝ ╚═════╝ ╚═╝  ╚═╝

-- ----------------------------------------------- --

if vim.loader then vim.loader.enable() end
package.loaded["lazyvim.config.options"] = true
local has_utils, utils = pcall(require, "config.utils")
if not has_utils then return end
_G.ConfigUtils = utils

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
    if vim.v.shell_error ~= 0 then
        vim.api.nvim_echo({
            { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
            { out, "WarningMsg" },
            { "\nPress any key to exit..." },
        }, true, {})
        vim.fn.getchar()
        os.exit(1)
    end
end
vim.opt.rtp:prepend(lazypath)

local has_lazy, lazy = pcall(require, "lazy")
local has_lazy_opts, lazy_opts = pcall(require, "config.lazy")
local has_lazyvim, lazyvim_opts = pcall(require, "config.lazyvim")
if not has_lazy or not has_lazy_opts or not has_lazyvim then return end
lazy.setup({
    {
        "LazyVim/LazyVim",
        import = "lazyvim.plugins",
        opts = lazyvim_opts,
    },
    { import = "plugins" },
}, lazy_opts)
