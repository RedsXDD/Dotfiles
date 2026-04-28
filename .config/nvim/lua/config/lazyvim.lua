local has_icons, icons = pcall(require, "config.icons")
if not has_icons then return {} end
icons = icons.get({ "kinds", "misc", "dap", "diagnostics", "git" })
return {
    icons = {
        kinds = icons.kinds,
        misc = { dots = icons.misc.dots },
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
    },
}
