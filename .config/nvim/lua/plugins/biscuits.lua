return {
    "code-biscuits/nvim-biscuits",
    enabled = false,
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
    config = function(_, opts)
        local biscuits = require("nvim-biscuits")
        Snacks.toggle({
            name = "Biscuits",
            get = function() return biscuits.should_render_biscuits end,
            set = function() biscuits.toggle_biscuits() end,
        }):map("<Leader>uB")
        biscuits.setup(opts)
    end,
}
