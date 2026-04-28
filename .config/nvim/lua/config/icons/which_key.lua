local M = {}

---@return table
---@param has_display boolean
function M.get(has_display)
    return has_display
            and {
                breadcrumb = "»",
                separator = "➜",
                ellipsis = "…",
                mappings = true,
            }
        or {
            breadcrumb = ">>",
            separator = ">",
            ellipsis = "...",
            mappings = false,
        }
end

return M
