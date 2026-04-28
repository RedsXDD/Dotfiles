local M = {}

---@return table
---@param has_display boolean
function M.get(has_display)
    return has_display
            and {
                installed = "✓",
                pending = "➜",
                uninstalled = "✗",
            }
        or {
            installed = "*",
            pending = ">",
            uninstalled = "X",
        }
end

return M
