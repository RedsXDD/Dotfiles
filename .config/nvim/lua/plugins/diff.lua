local has_icons, icons = pcall(require, "config.icons")
if not has_icons then return {} end
return {
    "nvim-mini/mini.diff",
    opts = {
        view = {
            signs = {
                add = icons.gitsigns.add,
                change = icons.gitsigns.add,
                delete = icons.gitsigns.add,
            },
        },
    },
}
