local M = {}

---@return table
---@param has_display boolean
function M.get(has_display)
    local ret = has_display
            and {
                Array = "  ",
                Boolean = " 󰨙 ",
                Class = "  ",
                Codeium = " 󰘦 ",
                Color = " 󰏘 ",
                Control = "  ",
                Collapsed = "  ",
                Constant = " 󰏿 ",
                Constructor = "  ",
                Copilot = "  ",
                Enum = "  ",
                EnumMember = "  ",
                Event = "  ",
                Field = "  ",
                File = " 󰈙 ",
                Function = " 󰊕 ",
                Interface = "  ",
                Key = "  ",
                Keyword = " 󰌋 ",
                Method = " 󰊕 ",
                Module = "  ",
                Namespace = " 󰦮 ",
                Null = "  ",
                Number = " 󰎠 ",
                Object = "  ",
                Operator = "  ",
                Package = "  ",
                Property = " 󰜢 ",
                Reference = "  ",
                Snippet = "  ",
                String = "  ",
                Struct = " 󰆼 ",
                Supermaven = "  ",
                TabNine = " 󰏚 ",
                Text = "  ",
                TypeParameter = "  ",
                Unit = " 󰑭 ",
                Value = "  ",
                Variable = " 󰀫 ",
            }
        or {
            Array = " [] ",
            Boolean = " 0/1 ",
            Class = " #=# ",
            Codeium = " {.} ",
            Color = " (*) ",
            Control = " %-% ",
            Collapsed = " <<< ",
            Constant = " Phi ",
            Constructor = " [?] ",
            Copilot = " GHC ",
            Enum = " A-Z ",
            EnumMember = " A-Z ",
            Event = " >>> ",
            Field = " [:] ",
            File = " [F] ",
            Function = " Fun ",
            Interface = " *-* ",
            Key = " Abc ",
            Keyword = " <*> ",
            Method = " FuM ",
            Module = " [#] ",
            Namespace = " ]-# ",
            Null = " (0) ",
            Number = " 123 ",
            Object = " { } ",
            Operator = " +/- ",
            Package = " [#] ",
            Property = " {+} ",
            Reference = " <-> ",
            Snippet = " < > ",
            String = " Abc ",
            Struct = " [=] ",
            Supermaven = " <S> ",
            TabNine = " Tb9 ",
            Text = " TxT ",
            TypeParameter = " <T> ",
            Unit = " 1-9 ",
            Value = " Abc ",
            Variable = " Var ",
        }

    ret.Folder = require("config.icons.misc").get(has_display).directory_icon
    if not has_display then ret.Folder = ret.Folder:gsub(" ", "ir") end
    ret.Folder = " " .. ret.Folder:gsub(" ", "") .. " "

    return ret
end

return M
