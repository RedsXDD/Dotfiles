return {
    "nvim-mini/mini.operators",
    opts = {
        evaluate = { prefix = "<leader>o=" },
        exchange = { prefix = "<leader>ox", reindent_linewise = true },
        multiply = { prefix = "<leader>om" },
        replace = { prefix = "<leader>oz", reindent_linewise = true },
        sort = { prefix = "<leader>os" },
    },
    keys = function(_, keys)
        local opts = LazyVim.opts("mini.operators")
        local mappings = {
            {
                "<leader>o",
                icon = { icon = "", color = "orange" },
                group = "operators",
                mode = { "n", "x" },
            },
            {
                opts.evaluate.prefix,
                icon = { icon = "󰡱", color = "green" },
                mode = { "n", "x" },
                desc = "Evaluate",
            },
            {
                opts.exchange.prefix,
                icon = { icon = "󰓡", color = "orange" },
                mode = { "n", "x" },
                desc = "Exchange",
            },
            {
                opts.multiply.prefix,
                icon = { icon = "󰎂", color = "yellow" },
                mode = { "n", "x" },
                desc = "Multiply",
            },
            {
                opts.replace.prefix,
                icon = { icon = "󰬲", color = "cyan" },
                mode = { "n", "x" },
                desc = "Replace",
            },
            {
                opts.sort.prefix,
                icon = { icon = "", color = "cyan" },
                mode = { "n", "x" },
                desc = "Sort",
            },
        }
        mappings = vim.tbl_filter(
            function(m) return m[1] and #m[1] > 0 end,
            mappings
        )

        -- Lazy load keymaps onto which-key.
        LazyVim.on_load("which-key.nvim", function()
            local has_which_key, which_key = pcall(require, "which-key")
            if not has_which_key then return end
            which_key.add(mappings)
        end)

        return vim.list_extend(mappings, keys)
    end,
}
