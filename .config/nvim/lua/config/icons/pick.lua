local M = {}

---@return table
---@param has_display boolean
function M.get(has_display)
    return has_display and {
        prompt_cursor = "▏",
        prompt_prefix = " ",
    } or {
        prompt_cursor = "_",
        prompt_prefix = "-> ",
    }
end

return M
