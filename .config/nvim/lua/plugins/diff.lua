local has_icons, icons = pcall(require, "config.icons")
if not has_icons then return {} end
icons = icons.get("git")
return {
    "nvim-mini/mini.diff",
    opts = {
        view = {
            signs = {
                add = icons.add,
                change = icons.change,
                delete = icons.delete,
            },
        },
    },
}
