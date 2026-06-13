return {
    colorscheme = function()
        if ConfigUtils.is_tty then
            vim.cmd.colorscheme(ConfigUtils.colorscheme.tty)
            vim.opt.termguicolors = false
            return
        end

        local has_theme, _ =
            pcall(require, ConfigUtils.colorscheme.main:gsub("-[^%-]*$", ""))
        if not has_theme then
            vim.cmd.colorscheme(ConfigUtils.colorscheme.normal)
            return
        end

        vim.cmd.colorscheme(ConfigUtils.colorscheme.main)
    end,
    news = {
        lazyvim = true,
        neovim = true,
    },
    icons = {
        kinds = ConfigUtils.icons.kinds,
        misc = { dots = ConfigUtils.icons.misc.dots },
        ft = {
            octo = ConfigUtils.icons.misc.gh,
            gh = ConfigUtils.icons.misc.gh,
            ["markdown.gh"] = ConfigUtils.icons.misc.gh,
        },
        dap = {
            Stopped = ConfigUtils.icons.dap.Stopped,
            Breakpoint = ConfigUtils.icons.dap.Breakpoint,
            BreakpointCondition = ConfigUtils.icons.dap.BreakpointCondition,
            BreakpointRejected = ConfigUtils.icons.dap.BreakpointRejected,
            LogPoint = ConfigUtils.icons.dap.LogPoint,
        },
        diagnostics = {
            Error = ConfigUtils.icons.diagnostics.Error,
            Warn = ConfigUtils.icons.diagnostics.Warn,
            Hint = ConfigUtils.icons.diagnostics.Hint,
            Info = ConfigUtils.icons.diagnostics.Info,
        },
        git = {
            added = ConfigUtils.icons.git.added,
            modified = ConfigUtils.icons.git.modified,
            removed = ConfigUtils.icons.git.removed,
        },
    },
}
