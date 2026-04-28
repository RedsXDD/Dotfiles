local M = {}

---@return table
---@param has_display boolean
function M.get(has_display)
    return has_display
            and {
                tab = "» ",
                trail = "·",
                nbsp = "␣",
                extends = "▸",
                precedes = "◂",
            }
        or {
            tab = "- ",
            trail = ".",
            nbsp = "_",
            extends = ">",
            precedes = "<",
        }
end

return M
