return {
    "saghen/blink.cmp",
    opts = {
        signature = { enabled = true },
        keymap = {
            preset = "default",
            ["<C-p>"] = { "snippet_backward", "select_prev", "fallback" },
            ["<C-n>"] = {
                function(cmp)
                    local mode = vim.api.nvim_get_mode().mode
                    if mode == "i" and not cmp.snippet_active() then
                        return cmp.show()
                    end
                end,
                "snippet_forward",
                "select_next",
                "fallback",
            },
            ["<C-y>"] = {
                "select_and_accept",
                "fallback",
            },
        },
        cmdline = {
            completion = {
                list = {
                    selection = {
                        preselect = false,
                    },
                },
            },
        },
        completion = {
            menu = {
                scrolloff = 1,
                auto_show = true,
                auto_show_delay_ms = vim.o.timeoutlen,
                draw = {
                    columns = {
                        { "kind_icon" },
                        { "label", "label_description" },
                    },
                },
            },
            documentation = {
                auto_show = true,
                auto_show_delay_ms = 500,
                window = { scrollbar = true },
            },
        },
    },
}
