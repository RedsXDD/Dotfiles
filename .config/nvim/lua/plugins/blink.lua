return {
    "saghen/blink.cmp",
    dependencies = { "L3MON4D3/LuaSnip", "rafamadriz/friendly-snippets" },
    event = { "InsertEnter", "CmdlineEnter" },
    build = vim.g.lazyvim_blink_main and "cargo build --release",
    opts = {
        keymap = {
            preset = "none",
            ["<C-n>"] = { "show", "select_next", "snippet_forward" },
            ["<C-p>"] = { "show", "select_prev", "snippet_backward" },

            ["<C-j>"] = { "show", "select_next", "fallback" },
            ["<C-k>"] = { "show", "select_prev", "fallback" },
            ["<Tab>"] = { "select_next", "fallback" },
            ["<S-Tab>"] = { "select_prev", "fallback" },

            ["<C-space>"] = { "show", "show_documentation", "fallback" },
            ["<C-b>"] = { "scroll_documentation_up", "fallback" },
            ["<C-f>"] = { "scroll_documentation_down", "fallback" },

            ["<C-e>"] = { "hide", "fallback" },
            ["<C-y>"] = { "select_and_accept", "fallback" },
        },
        signature = { enabled = true },
        cmdline = {
            completion = {
                list = {
                    selection = {
                        preselect = true,
                    },
                },
            },
        },
        completion = {
            trigger = { prefetch_on_insert = true },
            menu = {
                max_height = 15,
                auto_show = true,
                draw = {
                    padding = 0,
                    treesitter = { "lsp" },
                    columns = { { "kind_icon" }, { "label", "label_description" } },
                },
            },
            documentation = {
                auto_show = true,
                auto_show_delay_ms = 50,
            },
        },
    },
}
