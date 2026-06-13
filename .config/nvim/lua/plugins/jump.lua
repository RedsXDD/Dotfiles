local use_flash = false
return {
    {
        "folke/flash.nvim",
        enabled = use_flash,
        opts = { label = { uppercase = false } },
    },
    {
        "nvim-mini/mini.jump",
        enabled = not use_flash,
        keys = {
            { "F", mode = { "n", "x" } },
            { "f", mode = { "n", "x" } },
            { "T", mode = { "n", "x" } },
            { "t", mode = { "n", "x" } },
        },
        opts = {
            delay = { highlight = 1 },
        },
    },
    {
        "nvim-mini/mini.jump2d",
        enabled = not use_flash,
        keys = {
            { "s", mode = { "n", "x" } },
        },
        opts = {
            view = {
                dim = true,
                n_steps_ahead = 10000,
            },
            allowed_windows = {
                not_current = false,
            },
            mappings = {
                start_jumping = "s",
            },
        },
    },
}
