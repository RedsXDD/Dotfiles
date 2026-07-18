return {
    "mrjones2014/smart-splits.nvim",
    cond = vim.env.TERM == "wezterm" and not vim.env.ZELLIJ,
    opts = {},
    keys = {
        {
            "<C-H>",
            function() require("smart-splits").move_cursor_left() end,
            { silent = true, desc = "navigate left" },
        },
        {
            "<C-J>",
            function() require("smart-splits").move_cursor_down() end,
            { silent = true, desc = "navigate down" },
        },
        {
            "<C-K>",
            function() require("smart-splits").move_cursor_up() end,
            { silent = true, desc = "navigate up" },
        },
        {
            "<C-L>",
            function() require("smart-splits").move_cursor_right() end,
            { silent = true, desc = "navigate right" },
        },
    },
}
