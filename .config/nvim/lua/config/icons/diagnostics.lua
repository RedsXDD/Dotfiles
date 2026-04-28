local M = {}

---@return table
---@param has_display boolean
function M.get(has_display)
    return has_display
            and {
                Error = " ",
                Warn = " ",
                Hint = " ",
                Info = " ",
            }
        or {
            Error = "E",
            Warn = "W",
            Hint = "H",
            Info = "I",
        }
end

return M
