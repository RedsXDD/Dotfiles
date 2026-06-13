return {
    { "nvim-tree/nvim-web-devicons", enabled = false },
    {
        "nvim-mini/mini.icons",
        opts = {
            style = (function()
                return ConfigUtils.is_tty and "ascii" or "glyph"
            end)(),
        },
    },
}
