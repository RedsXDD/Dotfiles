local M = {}

---@return table
---@param has_display boolean
function M.get(has_display)
    return has_display
            and {
                foldopen = "",
                foldclose = "",
                fold = "·",
                foldsep = "│",
                diff = "╱",
                eob = "󰜥",
            }
        or {
            foldopen = "-",
            foldclose = ">",
            fold = "-",
            foldsep = "|",
            diff = "/",
            eob = "~",
            horiz = "-",
            horizup = "-",
            horizdown = "-",
            vert = "|",
            vertleft = "|",
            vertright = "|",
            verthoriz = "+",
        }
end

return M
