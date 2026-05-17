-- vim:fileencoding=utf-8:foldmethod=marker

--[[
	-- Modes:
	"n" = normal mode.
	"v" = visual mode.
	"x" = visual block mode.
	"i" = insert mode.
	"c" = command mode.
	"t" = terminal mode.
]]

local has_utils, utils = pcall(require, "config.utils")
if not has_utils then return end

local map = utils.map
local delmap = utils.delmap
local center_map = utils.center_map

-- Remove some LazyVim default keymaps:
delmap("n", "<Leader><Leader>")
delmap("n", "<Leader>:")
delmap("n", "<Leader>`")
delmap("n", "<Leader>K")
delmap("n", "<Leader>l")
delmap("n", "<Leader>cm")
delmap("n", "<Leader>|")
delmap("n", "<Leader>ft")
delmap("n", "<Leader>fT")
delmap({ "i", "x", "n", "s" }, "<C-s>")

map({ modes = "i", keys = "<C-u>", func = "<Nop>", desc = "Disable <C-u> on insert mode." })

-- Window split.
-- stylua: ignore start
map({ icon = { icon = "", color = "blue" }, keys = "<Leader>-", func = "<CMD>vsplit | enew<CR>", desc = "Create vertical split." })
map({ icon = { icon = "", color = "blue" }, keys = "<Leader>_", func = "<CMD>split | enew<CR>", desc = "Create horizontal split." })
-- stylua: ignore end

-- Clipboard management.
-- stylua: ignore start
map({ modes = "nx", icon = { icon = "", color = "yellow" }, keys = "<Leader>y", func = '"+y', desc = "Copy to primary clipboard." })
map({ modes = "nx", icon = { icon = "󰆒", color = "yellow" }, keys = "<Leader>p", func = '"+p', desc = "Paste from primary clipboard." })
map({ modes = "nx", icon = { icon = "󰆒", color = "yellow" }, keys = "<Leader>P", func = '"+P', desc = "Force-Paste from primary clipboard." })
-- stylua: ignore end

-- Move currently actively selected split to the left/bottom/top/right.
map({ modes = "n", keys = "<C-S-Left>", func = "<CMD>wincmd H<CR>", desc = "Move split window to the left." })
map({ modes = "n", keys = "<C-S-Down>", func = "<CMD>wincmd J<CR>", desc = "Move split window to the bottom." })
map({ modes = "n", keys = "<C-S-Up>", func = "<CMD>wincmd K<CR>", desc = "Move split window to the top." })
map({ modes = "n", keys = "<C-S-Right>", func = "<CMD>wincmd L<CR>", desc = "Move split window to the right." })

-- Substitute commands:
-- stylua: ignore start
map({ modes = "v", icon = { icon = "󱈅", color = "purple" }, keys = "<Leader>o-", func = ":s///gc" .. string.rep("<Left>", 4), desc = "Choose string to substitute on selection." })
map({ modes = "v", icon = { icon = "󰒉", color = "purple" }, keys = "<Leader>o_", func = ":s///gc" .. string.rep("<Left>", 3), desc = "Substitute on selection." })
map({ modes = "n", icon = { icon = "", color = "yellow" }, keys = "<Leader>o-", func = ":s///gc" .. string.rep("<Left>", 4), desc = "Substitute string." })
map({ modes = "n", icon = { icon = "", color = "cyan" }, keys = "<Leader>o_", func = ":%s///gc" .. string.rep("<Left>", 4), desc = "Substitute string on the whole file." })
map({ modes = "n", icon = { icon = "", color = "yellow" }, keys = "<Leader>ow", func = ":s/\\<<C-r><C-w>\\>//gc" .. string.rep("<Left>", 3), desc = "Substitute word under cursor." })
map({ modes = "n", icon = { icon = "󰈬", color = "yellow" }, keys = "<Leader>oW", func = ":%s/\\<<C-r><C-w>\\>//gc" .. string.rep("<Left>", 3), desc = "Substitute word under cursor on the whole file." })
map({ modes = "n", icon = { icon = "󰙅", color = "red" }, keys = "<Leader>oq", func = ":cdo %s///gc" .. string.rep("<Left>", 4), desc = "Substitute string on the quickfix list." })
-- stylua: ignore end

-- stylua: ignore start
map({ modes = "n", keys = "<Leader>p",  icon = { icon = "", color = "purple" }, group = "packages", desc = "packages" })
map({ modes = "n", keys = "<Leader>pm", icon = { icon = "", color = "purple" }, func = "<CMD>Mason<CR>", desc = "Mason" })
map({ modes = "n", keys = "<Leader>pl", icon = { icon = "󰒲", color = "purple" }, func = "<CMD>Lazy<CR>", desc = "Lazy.nvim" })
map({ modes = "n", keys = "<Leader>pc", icon = { icon = "", color = "purple" }, func = "<CMD>Lazy check<CR>", desc = "Lazy.nvim check" })
map({ modes = "n", keys = "<Leader>ps", icon = { icon = "", color = "purple" }, func = "<CMD>Lazy sync<CR>", desc = "Lazy.nvim sync" })
map({ modes = "n", keys = "<Leader>pi", icon = { icon = "󰇚", color = "purple" }, func = "<CMD>Lazy install<CR>", desc = "Lazy.nvim install" })
map({ modes = "n", keys = "<Leader>pu", icon = { icon = "󰚰", color = "purple" }, func = "<CMD>Lazy update<CR>", desc = "Lazy.nvim update" })
map({ modes = "n", keys = "<Leader>pU", icon = { icon = "󰚰", color = "purple" }, func = "<CMD>MasonUpdate<CR>", desc = "Mason update" })
map({ modes = "n", keys = "<Leader>pe", icon = { icon = "", color = "purple" }, func = "<CMD>LazyExtras<CR>", desc = "LazyVim Extras" })
-- stylua: ignore end

-- Automatically center cursor.
if not vim.g.snacks_animate then
    center_map("G", "Center cursor when moving to the last line of buffer.")
    center_map("<C-d>", "Center cursor when moving a half page down.")
    center_map("<C-u>", "Center cursor when moving a half page up.")
    center_map("<C-f>", "Center cursor when moving a page down.")
    center_map("<C-b>", "Center cursor when moving a page up.")
    vim.keymap.set({ "n", "x" }, "n", [['Nn'[v:searchforward].'zzzv']], { silent = true, expr = true })
    vim.keymap.set({ "n", "x" }, "N", [['nN'[v:searchforward].'zzzv']], { silent = true, expr = true })
end
