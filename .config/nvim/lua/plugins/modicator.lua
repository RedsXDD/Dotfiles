return {
    "mawkler/modicator.nvim",
    cond = not U.is_tty,
    dependencies = { dir = os.getenv("HOME") .. "/Projects/neopywal.nvim" },
    event = "VeryLazy",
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
