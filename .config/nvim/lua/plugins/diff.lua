return {
    "nvim-mini/mini.diff",
    opts = {
        view = {
            signs = {
                add = I.git.add,
                change = I.git.change,
                delete = I.git.delete,
            },
        },
    },
}
