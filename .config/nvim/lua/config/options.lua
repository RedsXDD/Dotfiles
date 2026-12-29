local g = vim.g
local o = vim.o
local opt = vim.opt

local snacks_animate = true
if vim.g.neovide then snacks_animate = false end
vim.g.snacks_animate = snacks_animate

-- Show the current document symbols location from Trouble in lualine.
-- You can disable this for a buffer by setting `vim.b.trouble_lualine = false`
vim.g.trouble_lualine = not LazyVim.has("nvim-navic")

-- Lua LSP.
vim.g.lazyvim_lua_lsp = "emmylua_ls"

-- UI.
o.guifont = "JetBrainsMono Nerd Font,Noto_Color_Emoji:h14" -- The font used in graphical Neovim applications.
o.termguicolors = not O.is_tty -- True color support.
o.statusline = "%<" -- Empty statusline (Useful for cleaning starter pages from plugins).
-- o.winbar = "%=%m %f" -- Similar to statusline but displayed right below tabline.
o.showtabline = 0 -- When to display tabpages (0: never, 1: only if there are at least two tab pages, 2: always).
o.cursorcolumn = false -- Highlight current column.
o.colorcolumn = "80" -- Highlight column at `x` characters.
o.cmdheight = 2 -- More space in the Neovim command line for displaying messages.
o.showcmd = false -- Do(Don't) show (partial) command in the last line of the screen.
o.winblend = 0 -- Enables pseudo-transparency for a floating window.
o.scrolloff = 8 -- Minimal number of screen lines to keep above and below the cursor (TIP: setting to 999 automatically centers cursor).
o.wrap = true -- Enable/disable text wrapping.
o.hlsearch = true -- Highlight all matches on previous search pattern.
o.inccommand = "split" -- Preview substitutions live, as you type!
o.listchars = I.listchars -- Characters used for certain whitespace characters.
o.fillchars = I.fillchars -- Characters to fill the statuslines, vertical separators and special lines in the window.
-- o.winborder = I.misc.float_border

-- Editor.
o.syntax = "off"
o.spell = false -- Enable/disable spell checking.
o.incsearch = true -- While typing a search command, show where the pattern, as it was typed so far, matches.
o.fileencoding = "utf-8" -- The encoding written to a file.
o.hidden = true -- Does not close file when opening a new one.
opt.iskeyword:remove("-") -- Add or remove characters as part of keywords.
opt.runtimepath:remove("/usr/share/vim/vimfiles") -- Separate vim plugins from Neovim in case vim still in use.
o.showmatch = true -- When a bracket is inserted, briefly jump to the matching one.
o.matchtime = 2 -- Tenths of a second to show the matching paren, when 'showmatch' is set.
g.matchparen_timeout = 2
g.matchparen_insert_timeout = 2
opt.matchpairs:append("<:>") -- Treat "<,>" as valid bracket pairs.
-- opt.spell = true -- Enable spell checking by default.
o.textwidth = 300 -- Maximum width of text that is being inserted. A longer line will be broken after white space to get this width.
o.whichwrap = "bs<>[]hl" -- Which "horizontal" keys are allowed to travel to prev/next line.
o.nrformats = "bin,hex,alpha"

-- File history.
o.backup = true -- Creates a backup file.
o.undofile = true -- Creates a undo file.
o.swapfile = true -- Creates a swap file.
o.writebackup = true -- Creates a backup file before overwritting a file.
o.updatetime = 250 -- Save swap file and trigger CursorHold.
o.history = 10000 -- Set the amount of commands to be saved in history.
o.backupdir = vim.fn.stdpath("state") .. "/backup//" -- Directory to store backup files.
o.undodir = vim.fn.stdpath("state") .. "/undo//" -- Directory to store undo files.
o.directory = vim.fn.stdpath("state") .. "/swap//" -- Directory to store swap files.

-- Completion menu.
o.wildmenu = true -- When on, pressing <Tab> on the command-line will open a completion menu.
o.pumblend = 0 -- Pop up menu transparency.
o.pumheight = 15 -- Maximum number of entries in a popup.
o.completeopt = "menuone,noinsert,noselect,preview,fuzzy,popup" -- options for completion menu.
opt.complete:append(",kspell") -- Enable auto complete with spell checking.

-- Indentation.
o.autoindent = true -- Copy indent from current line when starting a new line.
o.breakindent = true -- Every wrapped line will continue visually indented (same amount of space as the beginning of that line).
o.cindent = true -- Get the amount of indent for line {lnum} according the C indenting rules, as with 'cindent'.
o.softtabstop = -1 -- Number of spaces that a <Tab> counts for while performing editing operations, like inserting a <Tab> or using <BS> (if negative, shiftwidth value is used).
o.shiftwidth = 0 -- Width for auto indents (if set to 0, tabstop value is used).
o.tabstop = 4 -- Number of columns occupied by a tab.
o.smarttab = true -- When on, a <Tab> in front of a line inserts blanks according to 'shiftwidth'.

-- Folds.
o.foldenable = false
o.foldcolumn = "0" -- When and how to draw the foldcolumn.
o.foldlevelstart = 99 -- Sets `foldlevel` when starting to edit another buffer in a window.
-- o.foldminlines = 1 -- Sets the number of screen lines above which a fold can be displayed closed.
-- o.foldnestmax = 3 -- Sets the maximum nesting of folds for the "indent" and "syntax" methods.
