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
if not has_lazy then return end

local has_icons, icons = pcall(require, "config.icons")
if not has_icons then return {} end

lazy.setup({
    spec = {
        {
            "LazyVim/LazyVim",
            import = "lazyvim.plugins",
            opts = {
                icons = {
                    misc = {
                        dots = icons.misc.dots,
                    },
                    ft = {
                        octo = icons.misc.gh,
                        gh = icons.misc.gh,
                        ["markdown.gh"] = icons.misc.gh,
                    },
                    dap = {
                        Stopped = icons.dap.Stopped,
                        Breakpoint = icons.dap.Breakpoint,
                        BreakpointCondition = icons.dap.BreakpointCondition,
                        BreakpointRejected = icons.dap.BreakpointRejected,
                        LogPoint = icons.dap.LogPoint,
                    },
                    diagnostics = {
                        Error = icons.diagnostics.Error,
                        Warn = icons.diagnostics.Warn,
                        Hint = icons.diagnostics.Hint,
                        Info = icons.diagnostics.Info,
                    },
                    git = {
                        added = icons.git.added,
                        modified = icons.git.modified,
                        removed = icons.git.removed,
                    },
                    kinds = icons.kinds,
                },
                colorscheme = function()
                    local has_neopywal, _ = pcall(require, "neopywal")
                    if not has_neopywal then
                        vim.cmd.colorscheme(vim.env.DISPLAY ~= nil and "desert" or "wildcharm")
                        vim.opt.termguicolors = vim.env.DISPLAY ~= nil
                        return
                    end
                    if vim.env.DISPLAY == nil then
                        vim.cmd.colorscheme("wildcharm")
                        return
                    end

                    vim.cmd.colorscheme("neopywal-dark")
                end,
            },
        },
        { import = "plugins" },
    },
    defaults = {
        lazy = true,
        version = false, -- Always use the latest git commit.
        -- version = "*", -- Try installing the latest stable version for plugins that support semver.
    },
    install = { colorscheme = { "neopywal", vim.env.DISPLAY ~= nil and "habamax" or "desert" } },
    checker = {
        enabled = true, -- Automatically check for plugin updates.
        notify = false, -- Turn on/off notifications whenever plugin updates are avaliable.
    },
    change_detection = {
        enabled = false, -- Automatically check for config file changes and reload the ui.
        notify = false, -- Turn on/off notifications whenever plugin changes are made.
    },
    ui = {
        border = icons.misc.border,
        title = " Lazy.nvim ",
        icons = icons.lazy,
    },
    profiling = {
        -- Enables extra stats on the debug tab related to the loader cache.
        -- Additionally gathers stats about all package.loaders
        loader = true,
        -- Track each new require in the Lazy profiling tab
        require = true,
    },
    performance = {
        rtp = {
            -- Disable some rtp plugins:
            disabled_plugins = {
                "gzip",
                "matchit",
                "matchparen",
                "netrwPlugin",
                "tarPlugin",
                "tohtml",
                "tutor",
                "zipPlugin",
            },
        },
    },
})
