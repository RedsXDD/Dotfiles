return {
    "folke/noice.nvim",
    dependencies = {
        "MunifTanjim/nui.nvim",
        "folke/snacks.nvim",
    },
    event = "VeryLazy",
    opts = {
        presets = {
            command_palette = false, -- Centers cmdline.
            long_message_to_split = true,
            inc_rename = true,
        },
    },
}
