return {
    "neovim/nvim-lspconfig",
    init = function()
        if not vim.lsp then return end

        ---@diagnostic disable-next-line: unnecessary-if
        if vim.lsp.log and vim.lsp.log.set_level then
            vim.lsp.log.set_level("off")
            return
        end

        ---@diagnostic disable-next-line: unnecessary-if, deprecated
        if vim.lsp.set_log_level then vim.lsp.set_log_level("off") end
    end,
    opts = {
        inlay_hints = (function()
            vim.diagnostic.config({
                update_in_insert = false,
                virtual_text = { source = "if_many" },
            })
            return { enabled = false }
        end)(),
        diagnostics = {
            update_in_insert = false,
            virtual_text = { spacing = 4 },
            underline = true,
            severity_sort = true,
            float = { border = "rounded" },
        },
        servers = {
            ["*"] = {
                -- Throttle LSP requests.
                capabilities = {
                    textDocument = {
                        completion = {
                            completionItem = {
                                snippetSupport = true,
                            },
                        },
                        -- Reduce frequency of semantic tokens.
                        semanticTokens = {
                            range = true, -- Only highlight visible range.
                            full = false, -- Disable full-file semantic highlighting.
                        },
                    },
                },
            },
        },
    },
}
