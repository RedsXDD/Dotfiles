return {
    "nvim-mini/mini.surround",
    opts = {
        respect_selection_type = true,
        mappings = {
            add = "<Leader>oa", -- Add surrounding in Normal and Visual modes
            delete = "<Leader>od", -- Delete surrounding
            find = "<Leader>of", -- Find surrounding (to the right)
            find_left = "<Leader>oF", -- Find surrounding (to the left)
            highlight = "<Leader>oh", -- Highlight surrounding
            replace = "<Leader>op", -- Replace surrounding
            update_n_lines = "<Leader>on", -- Update `n_lines`
        },
    },
    keys = function(_, keys)
        local opts = LazyVim.opts("mini.surround")
        local mappings = {
            { "<Leader>o", group = "surround", mode = { "n", "x" } },
            {
                opts.mappings.add,
                desc = "Add Surrounding",
                mode = { "n", "x" },
            },
            { opts.mappings.delete, desc = "Delete Surrounding" },
            { opts.mappings.find, desc = "Find Right Surrounding" },
            { opts.mappings.find_left, desc = "Find Left Surrounding" },
            { opts.mappings.highlight, desc = "Highlight Surrounding" },
            { opts.mappings.replace, desc = "Replace Surrounding" },
            {
                opts.mappings.update_n_lines,
                desc = "Update `MiniSurround.config.n_lines`",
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
