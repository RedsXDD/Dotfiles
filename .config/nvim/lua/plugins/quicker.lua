return {
    "stevearc/quicker.nvim",
    ft = "qf",
    opts = {
        trim_leading_whitespace = "all",
        use_default_opts = false,
        opts = {
            buflisted = false,
            number = true,
            relativenumber = true,
            signcolumn = "auto",
            winfixheight = true,
            wrap = true,
        },
        highlight = {
            load_buffers = true,
        },
        type_icons = {
            E = I.diagnostics.Error,
            W = I.diagnostics.Warn,
            I = I.diagnostics.Info,
            N = I.dap.Debug,
            H = I.diagnostics.Hint,
        },
        -- Border characters
        borders = {
            vert = "┃",

            -- Strong headers separate results from different files
            strong_header = "━",
            strong_cross = "╋",
            strong_end = "┫",

            -- Soft headers separate results within the same file
            soft_header = "╌",
            soft_cross = "╂",
            soft_end = "┨",
        },
        keys = {
            {
                ">",
                function()
                    require("quicker").expand({
                        before = 2,
                        after = 2,
                        add_to_existing = true,
                    })
                end,
                desc = "Expand quickfix context",
            },
            {
                "<",
                function() require("quicker").collapse() end,
                desc = "Collapse quickfix context",
            },
        },
    },
}
