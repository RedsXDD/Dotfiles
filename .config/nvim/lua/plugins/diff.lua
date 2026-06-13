return {
    "nvim-mini/mini.diff",
    opts = {
        view = {
            signs = {
                add = ConfigUtils.icons.git.add,
                change = ConfigUtils.icons.git.change,
                delete = ConfigUtils.icons.git.delete,
            },
        },
    },
}
