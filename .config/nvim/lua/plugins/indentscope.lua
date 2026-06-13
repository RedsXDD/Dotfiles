return {
    "nvim-mini/mini.indentscope",
    enabled = false,
    opts = {
        symbol = ConfigUtils.icons.misc.indent,
        draw = {
            delay = 0,
            animation = LazyVim.has("mini.indentscope") and require(
                "mini.indentscope"
            ).gen_animation.none() or nil,
        },
        options = {
            n_lines = 100,
        },
    },
}
