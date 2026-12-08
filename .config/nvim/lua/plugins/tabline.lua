vim.opt.showtabline = 0
local use_tabline = false
return {
    {
        "akinsho/bufferline.nvim",
        enabled = vim.o.showtabline > 0 and not use_tabline,
    },
    {
        "nvim-mini/mini.tabline",
        dependencies = { "nvim-mini/mini.icons" },
        event = "LazyFile",
        enabled = vim.o.showtabline > 0 and use_tabline,
        opts = function()
            local disabled_filetypes =
                { "snacks_dashboard", "dashboard", "alpha", "starter" }
            vim.api.nvim_create_autocmd("FileType", {
                desc = "Auto disable mini.tabline on certain filetypes.",
                group = vim.api.nvim_create_augroup(
                    "augroup_" .. "auto_disable_mini_tabline",
                    { clear = true }
                ),
                pattern = disabled_filetypes,
                callback = function() vim.b.minitabline_disable = true end,
            })

            return {
                show_icons = not U.is_tty,
                set_vim_settings = true, -- Whether to set Vim's settings for tabline (make it always shown and allow hidden buffers).
                tabpage_section = "right", -- Where to show tabpage section in case of multiple vim tabpages.
            }
        end,
    },
}
