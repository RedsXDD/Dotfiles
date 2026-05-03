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

-- Setup lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
    local lazyrepo = "https://github.com/folke/lazy.nvim.git"
    local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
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
if not has_lazy or not has_lazyvim or not has_lazy_opts then return end

local colorscheme = {
    main = "neopywal-dark",
    normal = "habamax",
    tty = "desert",
}

local function set_colorscheme()
    local has_theme, _ = pcall(require, colorscheme.main:gsub("-[^%-]*$", ""))
    if vim.env.DISPLAY == nil or not has_theme then
        vim.cmd.colorscheme(vim.env.DISPLAY ~= nil and colorscheme.main or colorscheme.tty)
        vim.opt.termguicolors = vim.env.DISPLAY ~= nil
        return
    end

    vim.cmd.colorscheme(colorscheme.main)
end

lazyvim_opts.colorscheme = set_colorscheme
lazy_opts.install.colorscheme = {
    colorscheme.main,
    vim.env.DISPLAY ~= nil and colorscheme.normal or colorscheme.tty,
}

lazy.setup({
    {
        "LazyVim/LazyVim",
        import = "lazyvim.plugins",
        opts = lazyvim_opts,
    },
    { import = "plugins" },
}, lazy_opts)
