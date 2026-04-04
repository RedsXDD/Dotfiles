return {
    "nvim-mini/mini.diff",
    opts = function(_, opts)
        local has_icons, icons = pcall(require, "custom.icons")
        if not has_icons then return {} end

        opts.view.signs.add = icons.gitsigns.add
        opts.view.signs.change = icons.gitsigns.add
        opts.view.signs.delete = icons.gitsigns.add

        return opts
    end,
}
