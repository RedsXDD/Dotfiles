return {
    { "folke/flash.nvim", enabled = false },
    {
        "nvim-mini/mini.jump",
        keys = {
            { "F", mode = { "n", "x" } },
            { "f", mode = { "n", "x" } },
            { "T", mode = { "n", "x" } },
            { "t", mode = { "n", "x" } },
        },
        opts = {
            delay = { highlight = 0 },
        },
    },
}
