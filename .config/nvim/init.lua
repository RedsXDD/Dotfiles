if vim.loader then vim.loader.enable() end
package.loaded["lazyvim.config.options"] = true

---@param msg string
---@param err? any
local function die(msg, err)
    vim.api.nvim_echo({
        { string.format("%s\n", tostring(msg)), "ErrorMsg" },
        err and { string.format("%s\n", tostring(err)), "WarningMsg" },
        { "\nPress any key to exit...", "ErrorMsg" },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
end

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
