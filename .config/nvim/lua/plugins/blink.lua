return {
    "saghen/blink.cmp",
    dependencies = {
        { "saghen/blink.lib" },
        { "mikavilpas/blink-ripgrep.nvim", version = "*" },
    },
    opts = {
        sources = {
            compat = {},
            default = { "lsp", "path", "snippets", "buffer", "ripgrep" },
            providers = {
                ripgrep = {
                    module = "blink-ripgrep",
                    name = "Ripgrep",
                    opts = {
                        backend = { customize_icon_highlight = true },
                    },
                    transform_items = function(_, items)
                        for _, item in ipairs(items) do
                            item.kind_icon = I.kinds.Ripgrep
                        end
                        return items
                    end,
                },
            },
        },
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
        signature = {
            enabled = true,
            window = { border = "none" },
        },
        completion = {
            menu = {
                border = "none",
                scrolloff = 1,
                auto_show = true,
                auto_show_delay_ms = 1000,
                draw = {
                    padding = { 0, 1 }, -- padding only on right side
                    components = {
                        kind_icon = {
                            text = function(ctx)
                                return " "
                                    .. ctx.kind_icon
                                    .. ctx.icon_gap
                                    .. " "
                            end,
                        },
                    },
                    columns = {
                        { "kind_icon" },
                        { "label", "label_description" },
                    },
                },
            },
            documentation = {
                auto_show = true,
                auto_show_delay_ms = 0,
                window = { border = "none", scrollbar = true },
            },
        },
    },
}
