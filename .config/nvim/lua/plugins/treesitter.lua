return {
    "nvim-treesitter/nvim-treesitter",
    opts = {
        indent = { enable = false },
        max_file_lines = 5000,
        sync_install = false,
        highlight = {
            enable = true,
            additional_vim_regex_highlighting = false,
            disable = function(_, buf)
                local function kb(n) return n * 1024 end

                ---@diagnostic disable-next-line: deprecated
                local uv = vim.uv or vim.loop
                local max_filesize = kb(100)
                local ok, stats =
                    pcall(uv.fs_stat, vim.api.nvim_buf_get_name(buf))

                if ok and stats and stats.size > max_filesize then
                    return true
                end
            end,
        },
    },
}
