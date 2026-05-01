local function augroup(name) return vim.api.nvim_create_augroup("augroup_" .. name, { clear = true }) end
vim.api.nvim_create_user_command("RR", function() vim.cmd("wa! | restart") end, {})

-- Don't insert comments on newlines.
vim.api.nvim_create_autocmd("FileType", {
    desc = "Disable inserting comments when creating a newline below one.",
    group = augroup("disable_newline_comments"),
    pattern = "*",
    callback = function() vim.o.formatoptions = vim.o.formatoptions:gsub("cro", "") end,
})

-- Properly set vim.o.foldmethod in LazyVim.
vim.api.nvim_create_autocmd("FileType", {
    desc = "Fix vim.o.foldmethod in LazyVim",
    group = augroup("proper_foldmethod_opt"),
    pattern = "*",
    callback = function()
        vim.defer_fn(function() vim.o.foldmethod = "marker" end, 1000)
    end,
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

--  Automatically deletes all trailing whitespace and newlines at end of file on save.
vim.api.nvim_create_autocmd("BufWritePre", {
    desc = "Automatically deletes all trailing whitespace and newlines at end of file on save.",
    group = augroup("delete_trailspace"),
    command = [[
		let currPos = getpos(".")
		%s/\s\+$//e
		%s/\n\+\%$//e
		call cursor(currPos[1], currPos[2])
	]],
})

-- Ensures that when exiting NeoVim, Zellij returns to normal mode.
vim.api.nvim_create_autocmd("VimLeave", {
    pattern = "*",
    command = "silent !zellij action switch-mode normal",
})
