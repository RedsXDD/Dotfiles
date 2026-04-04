return {
    "nvim-mini/mini.jump2d",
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
}
