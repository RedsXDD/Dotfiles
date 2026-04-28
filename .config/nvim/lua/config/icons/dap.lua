local M = {}

---@return table
---@param has_display boolean
function M.get(has_display)
    local ret = has_display
            and {
                Debug = " ",
                Stopped = { "󰁕 ", "DiagnosticWarn", "DapStoppedLine" },
                Breakpoint = " ",
                BreakpointCondition = " ",
                BreakpointRejected = { " ", "DiagnosticError" },
            }
        or {
            Debug = "% ",
            Stopped = { "-", "DiagnosticWarn", "DapStoppedLine" },
            Breakpoint = "*",
            BreakpointCondition = "?",
            BreakpointRejected = { "!", "DiagnosticError" },
        }

    ret.LogPoint = ".>"
    return ret
end

return M
