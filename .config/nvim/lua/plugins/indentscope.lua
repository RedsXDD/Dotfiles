return {
    "nvim-mini/mini.indentscope",
    optional = true,
    opts = function(_, opts)
        local has_icons, icons = pcall(require, "config.icons")
        if not has_icons then return opts end
        icons = icons.get("misc")

        opts.symbol = icons.indent
        opts.draw = {
            delay = 0,
            animation = require("mini.indentscope").gen_animation.none(),
        }
        opts.options = {
            n_lines = 100,
        }

        return opts
    end,
}
