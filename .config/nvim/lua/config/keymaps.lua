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

map("", "<Leader>-", "<CMD>vsplit | enew<CR>", "Create vertical split.")
map("", "<Leader>_", "<CMD>split | enew<CR>", "Create horizontal split.")

-- Clipboard management.
map("", "<Leader>y", '"*y', "Copy to primary clipboard.")
map("", "<Leader>p", '"*p', "Paste from primary clipboard.")
map("", "<Leader>P", '"*P', "Paste from primary clipboard.")

-- Move currently actively selected split to the left/bottom/top/right.
map("", "<C-S-Left>", "<CMD>wincmd H<CR>", "Move split window to the left.")
map("", "<C-S-Down>", "<CMD>wincmd J<CR>", "Move split window to the bottom.")
map("", "<C-S-Up>", "<CMD>wincmd K<CR>", "Move split window to the top.")
map("", "<C-S-Right>", "<CMD>wincmd L<CR>", "Move split window to the right.")

-- Substitute commands:
-- stylua: ignore start
map("v", "<Leader>o-", ":s///gc" .. string.rep("<Left>", 4), "Choose string to substitute on selection.")
map("v", "<Leader>o_", ":s///gc" .. string.rep("<Left>", 3), "Substitute on selection.")
map("n", "<Leader>o-", ":s///gc" .. string.rep("<Left>", 4), "Substitute string.")
map("n", "<Leader>o_", ":%s///gc" .. string.rep("<Left>", 4), "Substitute string on the whole file.")
map("n", "<Leader>ow", ":s/\\<<C-r><C-w>\\>//gc" .. string.rep("<Left>", 3), "Substitute word under cursor.")
map("n", "<Leader>oW", ":%s/\\<<C-r><C-w>\\>//gc" .. string.rep("<Left>", 3), "Substitute word under cursor on the whole file.")
map("n", "<Leader>oq", ":cdo %s///gc" .. string.rep("<Left>", 4), "Substitute string on the quickfix list.")
-- stylua: ignore start

-- Automatically center cursor.
-- stylua: ignore start
map({ "n", "x", "o" }, "n", [['Nn'[v:searchforward].'zzzv']], "Center cursor when moving to the next search result.", { silent = true, expr = true })
map({ "n", "x", "o" }, "N", [['nN'[v:searchforward].'zzzv']], "Center cursor when moving to the previous search result.", { silent = true, expr = true })
-- stylua: ignore end
if not vim.g.snacks_animate then
    center_map("G", "Center cursor when moving to the last line of buffer.")
    center_map("<C-d>", "Center cursor when moving a half page down.")
    center_map("<C-u>", "Center cursor when moving a half page up.")
    center_map("<C-f>", "Center cursor when moving a page down.")
    center_map("<C-b>", "Center cursor when moving a page up.")
end

-- Remove some LazyVim default keymaps:
delmap("n", "<Leader><Leader>")
delmap("n", "<Leader>:")
delmap("n", "<Leader>`")
delmap({ "i", "x", "n", "s" }, "<C-s>")
delmap("n", "<Leader>K")
delmap("n", "<Leader>l")
delmap("n", "<Leader>|")
map("i", "<C-u>", "<Nop>", "Disable <C-u> on insert mode.")
