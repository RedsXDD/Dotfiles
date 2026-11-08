return {
    { "nvim-tree/nvim-web-devicons", enabled = false },
    {
        "nvim-mini/mini.icons",
        opts = {
            style = (function() return U.is_tty and "ascii" or "glyph" end)(),
        },
    },
}
