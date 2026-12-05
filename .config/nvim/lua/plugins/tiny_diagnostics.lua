return {
    {
        "neovim/nvim-lspconfig",
        opts = { diagnostics = { virtual_text = false } },
    },
    {
        "rachartier/tiny-inline-diagnostic.nvim",
        priority = 1000,
        event = "LazyFile",
        opts = {
            preset = "simple",
            blend = {
                factor = 0.2, -- Similar to what's in neopywal.nvim.
            },
            options = {
                use_icons_from_diagnostic = true,
                set_arrow_to_diag_color = true,
                multilines = {
                    enabled = true,
                    tabstop = vim.o.tabstop,
                },
            },
        },
    },
}
