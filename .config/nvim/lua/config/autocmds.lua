local function augroup(name)
    return vim.api.nvim_create_augroup("augroup_" .. name, { clear = true })
end

vim.api.nvim_create_user_command(
    "RR",
    function() vim.cmd("wa! | restart") end,
    {}
)

-- Don't insert comments on newlines.
vim.api.nvim_create_autocmd("FileType", {
    desc = "Disable inserting comments when creating a newline below one.",
    group = augroup("disable_newline_comments"),
    pattern = "*",
    callback = function() vim.opt_local.formatoptions:remove("cro") end,
})

-- Properly highlight .kvconfig files.
vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
    desc = "Properly highlight.",
    group = augroup("hightlight_kvconfig_files"),
    pattern = "*.kvconfig",
    callback = function() vim.bo.filetype = "dosini" end,
})

-- Disable line numbers inside neovim's terminal.
vim.api.nvim_create_autocmd("TermOpen", {
    desc = "Disable line numbers inside neovim's terminal.",
    group = augroup("disable_linenumbers_on_term"),
    callback = function()
        vim.o.number = false
        vim.o.relativenumber = false
    end,
})

-- Set tmux filetype for *.tmux files.
vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
    desc = "Set tmux filetype for *.tmux files.",
    group = augroup("set_tmux_filetype"),
    pattern = "*.tmux",
    command = "set filetype=tmux",
})

-- Set bash filetype for PKGBUILD files.
vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
    desc = "Set bash filetype for PKGBUILD files.",
    group = augroup("set_pkgbuild_filetypes"),
    pattern = "*.PKGBUILD",
    command = "set filetype=bash",
})

-- Set bash filetype for SRCINFO files.
vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
    desc = "Set bash filetype for SRCINFO files.",
    group = augroup("set_srcinfo_filetypes"),
    pattern = "*.SRCINFO",
    command = "set filetype=dosini",
})

-- Ensures that when exiting NeoVim, Zellij returns to normal mode.
vim.api.nvim_create_autocmd("VimLeave", {
    pattern = "*",
    command = "silent !zellij action switch-mode normal",
})

vim.api.nvim_create_autocmd("FileType", {
    callback = function() vim.opt_local.winbar = "" end,
    pattern = {
        "alpha",
        "bash",
        "checkhealth",
        "dashboard",
        "fish",
        "fzf",
        "lazy",
        "lspinfo",
        "mason",
        "minifiles",
        "neo-tree",
        "NvimTree",
        "snacks_dashboard",
        "snacks_picker_list",
        "snacks_terminal",
        "TelescopePrompt",
        "Trouble",
        "zsh",
    },
})
