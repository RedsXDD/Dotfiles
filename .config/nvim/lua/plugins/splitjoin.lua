return {
    "nvim-mini/mini.splitjoin",
    opts = {
        detect = { separator = "[,;]" },
        mappings = {
            toggle = "<leader>oo",
            split = "<leader>ot",
            join = "<leader>oj",
        },
    },
    keys = function(_, keys)
        local opts = LazyVim.opts("mini.splitjoin")
        local mappings = {
            {
                "<leader>o",
                icon = { icon = "", color = "orange" },
                group = "operators",
                mode = { "n", "x" },
            },
            {
                opts.mappings.join,
                icon = { icon = "", color = "blue" },
                mode = { "n", "x" },
                desc = "Join arguments",
            },
            {
                opts.mappings.split,
                icon = { icon = "󰃻", color = "blue" },
                mode = { "n", "x" },
                desc = "Split arguments",
            },
            {
                opts.mappings.toggle,
                mode = { "n", "x" },
                desc = "Toggle arguments",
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
