return {
    "nvim-mini/mini.operators",
    keys = function(_, keys)
        local opts = LazyVim.opts("mini.operators")
        local mappings = {
            { "<Leader>o", mode = { "n", "x" }, desc = "operators" },
            { opts.evaluate.prefix, mode = { "n", "x" }, desc = "Evaluate" },
            { opts.exchange.prefix, mode = { "n", "x" }, desc = "Exchange" },
            { opts.multiply.prefix, mode = { "n", "x" }, desc = "Multiply" },
            { opts.replace.prefix, mode = { "n", "x" }, desc = "Replace" },
            { opts.sort.prefix, mode = { "n", "x" }, desc = "Sort" },
        }
        mappings = vim.tbl_filter(function(m) return m[1] and #m[1] > 0 end, mappings)
        --
        -- Apply keymaps to which-key.
        local has_which_key, which_key = pcall(require, "which-key")
        if not has_which_key then return end
        which_key.add(mappings)
        return vim.list_extend(mappings, keys)
    end,
    opts = {
        evaluate = {
            prefix = "<Leader>o=",
        },
        exchange = {
            prefix = "<Leader>ox",
            reindent_linewise = true,
        },
        multiply = {
            prefix = "<Leader>om",
        },
        replace = {
            prefix = "<Leader>or",
            reindent_linewise = true,
        },
        sort = {
            prefix = "<Leader>os",
        },
    },
}
