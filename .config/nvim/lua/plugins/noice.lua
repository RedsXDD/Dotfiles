return {
    "folke/noice.nvim",
    enabled = false,
    dependencies = {
        "MunifTanjim/nui.nvim",
        "folke/snacks.nvim",
    },
    opts = {
        presets = {
            command_palette = false, -- Centers cmdline.
            long_message_to_split = true,
            inc_rename = true,
            bottom_search = false,
        },
    },
}
