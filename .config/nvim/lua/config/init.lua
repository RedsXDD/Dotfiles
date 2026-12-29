---@class Neovim.config
local M = {
    get = {},
    is_tty = vim.env.DISPLAY == nil,
    colorscheme = {
        main = "neopywal-dark",
        fallback = "habamax",
        tty = "desert",
    },
}

---@param chdir boolean?
function M.toggle_mini_files(chdir)
    if not LazyVim.has("mini.files") then return end

    -- Prevent `require` from loading local files.
    local old_cwd = vim.uv.cwd()
    vim.fn.chdir("/tmp")
    local has_minifiles, files = pcall(require, "mini.files")
    if not has_minifiles then
        vim.notify("Mini.files could not be found.", vim.log.levels.ERROR)
        return
    end

    ---@diagnostic disable-next-line: param-type-mismatch
    vim.fn.chdir(old_cwd)

    local filepath = old_cwd
    if type(chdir) == "boolean" and chdir then
        filepath = vim.api.nvim_buf_get_name(0)
        filepath = filepath ~= "" and filepath or nil
    end

    if not files.close() then files.open(filepath, true) end
end

function M.get.lazy()
    return {
        install = {
            colorscheme = {
                M.colorscheme.main,
                not M.is_tty and M.colorscheme.normal or M.colorscheme.tty,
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
            if M.is_tty then
                vim.cmd.colorscheme(M.colorscheme.tty)
                vim.o.termguicolors = false
                return
            end

            local has_theme, _ =
                pcall(require, M.colorscheme.main:gsub("-[^%-]*$", ""))
            if not has_theme then
                vim.cmd.colorscheme(M.colorscheme.fallback)
                return
            end

            vim.cmd.colorscheme(M.colorscheme.main)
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
