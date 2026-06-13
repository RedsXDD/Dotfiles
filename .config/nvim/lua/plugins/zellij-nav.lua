return {
    "swaits/zellij-nav.nvim",
    cond = vim.env.ZELLIJ and true or false,
    keys = {
        {
            "<C-H>",
            "<CMD>ZellijNavigateLeftTab<CR>",
            { silent = true, desc = "navigate left or tab" },
        },
        {
            "<C-J>",
            "<CMD>ZellijNavigateDown<CR>",
            { silent = true, desc = "navigate down" },
        },
        {
            "<C-K>",
            "<CMD>ZellijNavigateUp<CR>",
            { silent = true, desc = "navigate up" },
        },
        {
            "<C-L>",
            "<CMD>ZellijNavigateRightTab<CR>",
            { silent = true, desc = "navigate right or tab" },
        },
    },
    opts = {},
}
