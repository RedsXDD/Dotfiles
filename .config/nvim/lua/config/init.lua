local M = { get = {} }
local is_tty = vim.env.DISPLAY == nil
local colorscheme = {
    main = "neopywal-dark",
    fallback = "habamax",
    tty = "desert",
}

function M.get.lazy()
    return {
        install = {
            colorscheme = {
                colorscheme.main,
                not is_tty and colorscheme.normal or colorscheme.tty,
            },
        },
        defaults = {
            lazy = true,
            version = false, -- Always use the latest git commit.
            -- version = "*", -- Try installing the latest stable version for plugins that support semver.
            concurrency = vim.uv.available_parallelism(),
        },
        rocks = {
            enabled = false,
        },
        checker = {
            enabled = true, -- Automatically check for plugin updates.
            notify = true, -- Turn on/off notifications whenever plugin updates are avaliable.
        },
        change_detection = {
            enabled = false, -- Automatically check for config file changes and reload the ui.
            notify = false, -- Turn on/off notifications whenever plugin changes are made.
        },
        ui = {
            backdrop = 50,
            border = "none",
            icons = I.lazy,
            title = " Lazy.nvim ",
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
                disabled_plugins = {
                    "2html_plugin",
                    "tohtml",
                    "getscript",
                    "getscriptPlugin",
                    "gzip",
                    "logipat",
                    "netrw",
                    "netrwPlugin",
                    "netrwSettings",
                    "netrwFileHandlers",
                    "matchit",
                    "tar",
                    "tarPlugin",
                    "rrhelper",
                    "spellfile_plugin",
                    "vimball",
                    "vimballPlugin",
                    "zip",
                    "zipPlugin",
                    "tutor",
                    "rplugin",
                    "syntax",
                    "synmenu",
                    "optwin",
                    "compiler",
                    "bugreport",
                    "ftplugin",
                },
            },
        },
    }
end

function M.get.lazyvim()
    return {
        news = {
            lazyvim = true,
            neovim = true,
        },
        colorscheme = function()
            if is_tty then
                vim.cmd.colorscheme(colorscheme.tty)
                vim.o.termguicolors = false
                return
            end

            local has_theme, _ =
                pcall(require, colorscheme.main:gsub("-[^%-]*$", ""))
            if not has_theme then
                vim.cmd.colorscheme(colorscheme.fallback)
                return
            end

            vim.cmd.colorscheme(colorscheme.main)
        end,
        icons = {
            kinds = I.kinds,
            misc = { dots = I.misc.dots },
            ft = {
                octo = I.misc.gh,
                gh = I.misc.gh,
                ["markdown.gh"] = I.misc.gh,
            },
            dap = {
                Stopped = I.dap.Stopped,
                Breakpoint = I.dap.Breakpoint,
                BreakpointCondition = I.dap.BreakpointCondition,
                BreakpointRejected = I.dap.BreakpointRejected,
                LogPoint = I.dap.LogPoint,
            },
            diagnostics = {
                Error = I.diagnostics.Error,
                Warn = I.diagnostics.Warn,
                Hint = I.diagnostics.Hint,
                Info = I.diagnostics.Info,
            },
            git = {
                added = I.git.added,
                modified = I.git.modified,
                removed = I.git.removed,
            },
        },
    }
end

return M
