local preset = "classic"
return {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
        preset = preset,
        icons = {
            rules = (function()
                if ConfigUtils.is_tty then return false end
                return {}
            end)(),
            breadcrumb = ConfigUtils.icons.which_key.breadcrumb,
            separator = ConfigUtils.icons.which_key.separator,
            ellipsis = ConfigUtils.icons.which_key.ellipsis,
            mappings = not ConfigUtils.is_tty,
        },
        keys = {
            scroll_up = "<C-k>",
            scroll_down = "<C-j>",
        },
        win = {
            border = preset ~= "classic"
                and ConfigUtils.icons.misc.float_border,
            height = { min = 10, max = 25 },
        },
    },
}
