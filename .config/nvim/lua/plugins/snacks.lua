local dashboard = require("config.dashboard").get("anime_girl")

-- local indent_hl = nil
local indent_hl = {
    "SnacksIndent1",
    "SnacksIndent2",
    "SnacksIndent3",
    "SnacksIndent4",
    "SnacksIndent5",
    "SnacksIndent6",
    "SnacksIndent7",
    "SnacksIndent8",
}

return {
    "folke/snacks.nvim",
    opts = {
        dashboard = dashboard,
        picker = {
            sources = {
                files = {
                    hidden = true,
                },
                explorer = {
                    hidden = true,
                },
            },
        },
        indent = {
            hl = indent_hl,
            char = I.misc.indent,
            scope = {
                enabled = true,
                hl = indent_hl,
                char = I.misc.indent,
            },
            chunk = {
                enabled = false,
                hl = indent_hl,
                char = {
                    corner_top = I.snacks.corner_top,
                    corner_bottom = I.snacks.corner_bottom,
                    horizontal = I.snacks.indent_horizontal,
                    vertical = I.misc.indent,
                    arrow = ">",
                },
            },
        },
    },
    keys = function(_, keys)
        local mappings = {
            {
                "<localleader>",
                group = "terminal",
                mode = { "n", "x" },
            },
            {
                "<localleader>\\",
                function() Snacks.terminal(nil, { cwd = LazyVim.root() }) end,
                desc = "Terminal (Root Dir)",
                mode = { "n", "x" },
            },
            {
                "<localleader>c",
                function() Snacks.terminal() end,
                desc = "Terminal (cwd)",
                mode = { "n", "x" },
            },
            {
                "<localleader>l",
                function() Snacks.terminal("lua") end,
                desc = "Terminal (lua)",
                mode = { "x" },
            },
            {
                "<localleader>p",
                function() Snacks.terminal("python") end,
                desc = "Terminal (python)",
                mode = { "n", "x" },
            },
            {
                "<localleader>n",
                function() Snacks.terminal("node") end,
                desc = "Terminal (node)",
                mode = { "n", "x" },
            },
            {
                "<localleader>b",
                function() Snacks.terminal("btm") end,
                desc = "Terminal (btm)",
                mode = { "n", "x" },
            },
        }
        mappings = vim.tbl_filter(
            function(m) return m[1] and #m[1] > 0 end,
            mappings
        )

        -- Lazy load keymaps onto which-key.
        LazyVim.on_load("which-key.nvim", function()
            local has_which_key, which_key = pcall(require, "which-key")
            if not has_which_key then return end
            which_key.add(mappings)
        end)

        return vim.list_extend(mappings, keys)
    end,
}
