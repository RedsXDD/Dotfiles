return {
    "neovim/nvim-lspconfig",
    opts = {
        inlay_hints = (function()
            vim.diagnostic.config({
                update_in_insert = false,
                virtual_text = { source = "if_many" },
            })
            return { enabled = false }
        end)(),
    },
}
