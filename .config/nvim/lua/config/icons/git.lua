local M = {}

---@return table
---@param has_display boolean
function M.get(has_display)
    return has_display
            and {
                added = " ",
                modified = " ",
                removed = " ",
                add = "▎",
                change = "▎",
                delete = "",
                topdelete = "",
                changedelete = "",
                untracked = "▎",
            }
        or {
            added = "[+]",
            modified = "[~]",
            removed = "[-]",
            add = "+",
            change = "~",
            delete = "-",
            topdelete = "^",
            changedelete = "<",
            untracked = "?",
        }
end

return M
