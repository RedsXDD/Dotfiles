return {
    "catgoose/nvim-colorizer.lua",
    enabled = false,
    event = "LazyFile",
    opts = {
        options = {
            display = {
                mode = "virtualtext",
                virtualtext = {
                    char = "●", -- "■",
                    position = "after",
                },
            },
            hex = {
                default = true,
                rgb = true,
                rgba = true,
                rrggbb = true,
                rrggbbaa = true,
                hash_aarrggbb = true,
                aarrggbb = true,
                no_hash = true,
            },
        },
    },
}
