return {
    {
        "kevinhwang91/nvim-ufo",
        dependencies = "kevinhwang91/promise-async",
        event = "LazyFile",
        keys = {
            { "zr", function() require("ufo").openFoldsExceptKinds() end },
            { "zm", function() require("ufo").closeFoldsWith() end },
            { "zR", function() require("ufo").openAllFolds() end },
            { "zM", function() require("ufo").closeAllFolds() end },
            {
                "]z",
                desc = "Next closed fold",
                function() require("ufo").goNextClosedFold() end,
            },
            {
                "[z",
                desc = "Previous closed fold",
                function() require("ufo").goPreviousClosedFold() end,
            },
        },
        opts = {
            provider_selector = function() return { "treesitter", "indent" } end,
            preview = {
                win_config = {
                    border = ConfigUtils.icons.misc.float_border,
                    maxheight = vim.opt.pumheight._value,
                    winblend = vim.opt.winblend._value,
                    winhighlight = "Normal:Pmenu,FloatBorder:Pmenu",
                },
                mappings = {
                    scrollU = "<C-u>",
                    scrollD = "<C-d>",
                    jumpTop = "[",
                    jumpBot = "]",
                    close = "q",
                    switch = "<Tab>",
                    trace = "<CR>",
                },
            },
        },
    },
    {
        "neovim/nvim-lspconfig",
        opts = {
            servers = {
                ["*"] = {
                    keys = {
                        {
                            "K",
                            desc = "Hover",
                            function()
                                local winid
                                local has_ufo, ufo = pcall(require, "ufo")
                                if not has_ufo then goto fallback end

                                winid = ufo.peekFoldedLinesUnderCursor()
                                if not winid then goto fallback end

                                do
                                    local bufnr =
                                        vim.api.nvim_win_get_buf(winid)
                                    local keys = {
                                        "a",
                                        "i",
                                        "o",
                                        "A",
                                        "I",
                                        "O",
                                        "gd",
                                        "gr",
                                    }
                                    for _, k in ipairs(keys) do
                                        -- Add a prefix key to fire `trace` action,
                                        -- if Neovim is 0.8.0 before, remap yourself.
                                        vim.keymap.set(
                                            "n",
                                            k,
                                            "<CR>" .. k,
                                            { noremap = false, buffer = bufnr }
                                        )
                                    end
                                    return
                                end

                                ::fallback::
                                return vim.lsp.buf.hover()
                            end,
                        },
                    },
                },
            },
        },
    },
}
