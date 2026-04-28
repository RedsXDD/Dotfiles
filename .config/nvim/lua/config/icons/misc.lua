local M = {}

---@return table
---@param has_display boolean
function M.get(has_display)
    return has_display
            and {
                gh = " ",
                dots = "󰇘",
                indent = "│",
                indent_left = "└",
                file_explorer = "󰉋 ",
                directory_icon = "󰉋 ",
                border = "none",
                float_border = "single",
            }
        or {
            gh = "[GH] ",
            dots = "...",
            indent = "|",
            indent_left = "`-",
            file_explorer = "E ",
            directory_icon = "D ",
            border = "none",
            float_border = { "+", "-", "+", "|", "+", "-", "+", "|" },
        }
end

return M
