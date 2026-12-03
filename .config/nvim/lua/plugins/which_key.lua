---@type false | "classic" | "modern" | "helix"
local preset = "classic"
return {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
        preset = preset,
        icons = {
            rules = (function()
                if U.is_tty then return false end
                return {}
            end)(),
            breadcrumb = I.which_key.breadcrumb,
            separator = I.which_key.separator,
            ellipsis = I.which_key.ellipsis,
            mappings = not U.is_tty,
        },
        keys = {
            scroll_up = "<C-k>",
            scroll_down = "<C-j>",
        },
        win = {
            border = preset ~= "classic" and vim.o.winborder,
            height = { min = 10, max = 25 },
        },
    },
}
