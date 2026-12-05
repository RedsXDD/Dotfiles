return {
    "mawkler/modicator.nvim",
    event = "LazyFile",
    cond = not U.is_tty,
    dependencies = { dir = os.getenv("HOME") .. "/Projects/neopywal.nvim" },
    init = function()
        vim.opt.cursorline = true
        vim.opt.number = true
        vim.opt.termguicolors = true
    end,
    opts = {
        show_warnings = true,
        integration = {
            lualine = {
                enabled = true,
                mode_section = "a",
                highlight = "bg",
            },
        },
    },
}
