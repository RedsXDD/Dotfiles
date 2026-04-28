return {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = function(_, lazyvim_opts)
        local has_icons, icons = pcall(require, "config.icons")
        if not has_icons then return lazyvim_opts end
        local is_tty = vim.env.DISPLAY == nil
        icons = icons.get({ "misc", "which_key" })

        local preset = "classic"
        local opts = {
            preset = preset,
            icons = {
                breadcrumb = icons.which_key.breadcrumb,
                separator = icons.which_key.separator,
                ellipsis = icons.which_key.ellipsis,
                mappings = icons.which_key.mappings,
            },
            keys = {
                scroll_up = "<C-k>",
                scroll_down = "<C-j>",
            },
            win = {
                border = preset ~= "classic" and icons.misc.float_border,
                height = { min = 10, max = 25 },
            },
        }

        if is_tty then opts.icons.rules = false end
        return vim.tbl_deep_extend("keep", opts, lazyvim_opts)
    end,
}
