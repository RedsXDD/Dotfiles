return {
    colorscheme = function()
        if U.is_tty then
            vim.cmd.colorscheme(U.colorscheme.tty)
            vim.opt.termguicolors = false
            return
        end

        local has_theme, _ =
            pcall(require, U.colorscheme.main:gsub("-[^%-]*$", ""))
        if not has_theme then
            vim.cmd.colorscheme(U.colorscheme.normal)
            return
        end

        vim.cmd.colorscheme(U.colorscheme.main)
    end,
    news = {
        lazyvim = true,
        neovim = true,
    },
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
