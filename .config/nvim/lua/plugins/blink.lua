return {
    "saghen/blink.cmp",
    opts = function(_, lazyvim_opts)
        local opts = {
            keymap = {
                preset = "default",
                ["<C-p>"] = { "snippet_backward", "select_prev", "fallback" },
                ["<C-j>"] = { "show", "select_next", "fallback" },
                ["<C-n>"] = {
                    function(cmp)
                        local mode = vim.api.nvim_get_mode().mode
                        if mode == "i" and not cmp.snippet_active() then return cmp.show() end
                    end,
                    "snippet_forward",
                    "show",
                    "select_next",
                    "fallback",
                },
                ["<C-y>"] = {
                    function(cmp)
                        if vim.api.nvim_get_mode().mode == "i" then
                            return cmp.select_and_accept()
                        else
                            return cmp.fallback()
                        end
                    end,
                },
            },
            cmdline = { completion = { list = { selection = { preselect = false } } } },
            completion = { menu = { draw = { columns = { { "kind_icon" }, { "label", "label_description" } } } } },
            signature = { enabled = true },
        }
        return vim.tbl_deep_extend("force", lazyvim_opts, opts)
    end,
}
