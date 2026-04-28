local M = {}

---@return table
---@param has_display boolean
function M.get(has_display)
    return has_display and {
        prompt_prefix = "  ",
        selection_caret = " ◆ ",
    } or {
        prompt_prefix = " > ",
        selection_caret = " * ",
    }
end

return M
