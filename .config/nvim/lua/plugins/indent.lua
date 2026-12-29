-- NOTE: may require to enable ui.mini-indentscope on LazyExtras.
local M = {
    enabled = false,
    rainbow_indents = true, -- snacks.nvim only.
    indent_hls = {
        "SnacksIndent1",
        "SnacksIndent2",
        "SnacksIndent3",
        "SnacksIndent4",
        "SnacksIndent5",
        "SnacksIndent6",
        "SnacksIndent7",
        "SnacksIndent8",
    },
}

return {
    {
        "folke/snacks.nvim",
        opts = {
            indent = {
                enabled = M.enabled,
                hl = M.rainbow_indents or M.indent_hls or nil,
                char = I.misc.indent,
                scope = {
                    enabled = true,
                    hl = M.rainbow_indents and M.indent_hls or nil,
                    char = I.misc.indent,
                },
                chunk = {
                    enabled = false,
                    hl = M.rainbow_indents and M.indent_hls or nil,
                    char = {
                        corner_top = I.snacks.corner_top,
                        corner_bottom = I.snacks.corner_bottom,
                        horizontal = I.snacks.indent_horizontal,
                        vertical = I.misc.indent,
                        arrow = ">",
                    },
                },
            },
        },
    },
    {
        "nvim-mini/mini.indentscope",
        enabled = M.enabled,
        opts = {
            symbol = I.misc.indent,
            draw = {
                delay = 0,
                animation = LazyVim.has("mini.indentscope") and require(
                    "mini.indentscope"
                ).gen_animation.none() or nil,
            },
            options = {
                n_lines = 100,
            },
        },
    },
}
