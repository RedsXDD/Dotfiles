return {
    "nvim-mini/mini.splitjoin",
    keys = function(_, keys)
        local opts = LazyVim.opts("mini.splitjoin")
        local mappings = {
            { "<Leader>o", mode = { "n", "x" }, desc = "operators" },
            { opts.mappings.toggle, mode = { "n", "x" }, desc = "Toggle arguments" },
            { opts.mappings.split, mode = { "n", "x" }, desc = "Split arguments" },
            { opts.mappings.join, mode = { "n", "x" }, desc = "Join arguments" },
        }
        mappings = vim.tbl_filter(function(m) return m[1] and #m[1] > 0 end, mappings)

        -- Apply keymaps to which-key.
        local has_which_key, which_key = pcall(require, "which-key")
        if not has_which_key then return end
        which_key.add(mappings)

        return vim.list_extend(mappings, keys)
    end,
    opts = {
        detect = { separator = "[,;]" },
        mappings = {
            toggle = "<Leader>oo",
            split = "<Leader>ot",
            join = "<Leader>oj",
        },
    },
}
