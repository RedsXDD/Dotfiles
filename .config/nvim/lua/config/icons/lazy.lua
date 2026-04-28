local M = {}

---@return table
---@param has_display boolean
function M.get(has_display)
    return has_display
            and {
                cmd = " ",
                config = "",
                event = " ",
                favorite = " ",
                ft = " ",
                init = " ",
                import = " ",
                keys = " ",
                lazy = "󰒲 ",
                -- loaded = "●",
                -- not_loaded = "○",
                loaded = "",
                not_loaded = "",
                plugin = " ",
                runtime = " ",
                require = "󰢱 ",
                source = " ",
                start = " ",
                task = "✔ ",
                list = {
                    "●",
                    "➜",
                    "★",
                    "‒",
                },
            }
        or {
            cmd = "[:]",
            config = "[?]",
            event = "[$]",
            favorite = "[*]",
            ft = "[FT]",
            init = "[^]",
            import = "[<]",
            keys = "[K]",
            lazy = "zzz",
            loaded = "@",
            not_loaded = "O",
            plugin = "[]",
            runtime = "{}",
            require = "<=",
            source = "</>",
            start = "[>]",
            task = "^",
            list = {
                "@",
                ">",
                "*",
                "-",
            },
        }
end

return M
