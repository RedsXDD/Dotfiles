return {
    "code-biscuits/nvim-biscuits",
    event = "LazyFile",
    dependencies = { "nvim-treesitter/nvim-treesitter" },
    opts = {
        -- cursor_line_only = true,
        min_distance = 3,
        prefix_string = "",
        -- trim_by_words = true,
        language_config = {
            markdown = { disabled = true },
        },
    },
}
