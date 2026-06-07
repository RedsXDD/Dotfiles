vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

vim.g.markdown_recommended_style = 0 -- Fix markdown indentation settings.
vim.g.autoformat = true -- LazyVim auto format.
-- vim.g.snacks_animate = not vim.g.neovide and true or false -- Set to `false` to globally disable all snacks animations.
vim.g.snacks_animate = true
vim.g.lazyvim_picker = "auto" -- Can be one of: auto, telescope, fzf. Enabled with `:LazyExtras`
vim.g.lazyvim_cmp = "auto" -- Can be one of: auto, nvim-cmp, blink.cmp. Enabled with `:LazyExtras`
vim.g.ai_cmp = false -- If the completion engine supports the AI source, use that instead of inline suggestions
vim.g.root_lsp_ignore = { "copilot" } -- Set LSP servers to be ignored when used with `util.root.detectors.lsp` for detecting the LSP root
vim.g.deprecation_warnings = false -- Hide deprecation warnings.

-- LazyVim root dir detection.
-- Each entry can be:
-- * the name of a detector function like `lsp` or `cwd`
-- * a pattern or array of patterns like `.git` or `lua`.
-- * a function with signature `function(buf) -> string|string[]`
vim.g.root_spec = { "lsp", { ".git", "lua" }, "cwd" }

-- Optionally setup the terminal to use.
-- This sets `vim.o.shell` and does some additional configuration for:
-- * pwsh
-- * powershell
-- LazyVim.terminal.setup("pwsh")

-- Show the current document symbols location from Trouble in lualine.
-- You can disable this for a buffer by setting `vim.b.trouble_lualine = false`
vim.g.trouble_lualine = true

local o = vim.opt
local has_icons, icons = pcall(require, "config.icons")
if has_icons then icons = icons.get({ "misc", "listchars", "fillchars" }) end

-- UI.
o.guifont = "JetBrainsMono Nerd Font,Noto_Color_Emoji:h14" -- The font used in graphical Neovim applications.
o.termguicolors = true -- True color support.
o.statusline = "%<" -- Empty statusline (Useful for cleaning starter pages from plugins).
-- o.winbar = "%=%m %f" -- Similar to statusline but displayed right below tabline.
o.laststatus = 3 -- Display one global statusline for all windows.
o.showtabline = 2 -- When to display tabpages (0: never, 1: only if there are at least two tab pages, 2: always).
o.statuscolumn = [[%!v:lua.LazyVim.statuscolumn()]]
o.cursorline = true -- Highlight current line.
-- o.cursorcolumn = true -- Highlight current column.
-- o.colorcolumn = "80" -- Highlight column at `x` characters.
o.cmdheight = 2 -- More space in the Neovim command line for displaying messages.
o.conceallevel = 2 -- Hide * markup for bold and italic, but not markers with substitutions.
-- o.showcmd = false -- Do not show (partial) command in the last line of the screen.
o.showmode = false -- Do not show the current mode in the last line of the screen.
o.winblend = 0 -- Enables pseudo-transparency for a floating window.
o.list = true -- Sets how Neovim will display certain whitespace characters in the editor.
o.number = false -- Enable line numbers.
o.relativenumber = false -- Enable relative line numbers.
o.ruler = false -- Disable the default ruler.
o.scrolloff = 999 -- Minimal number of screen lines to keep above and below the cursor (TIP: setting to 999 automatically centers cursor).
o.sidescrolloff = 8 -- Minimal number of screen columns to keep on either side of cursor if wrap is `false`.
o.signcolumn = "yes" -- Always show the signcolumn, otherwise it would shift the text each time.
o.wrap = true -- Enable/disable text wrapping.
o.linebreak = true -- Warp lines at the end of words.
o.hlsearch = true -- Highlight all matches on previous search pattern.
o.inccommand = "split" -- Preview substitutions live, as you type!
if has_icons then o.listchars = icons.listchars end -- Characters used for certain whitespace characters.
if has_icons then o.fillchars = icons.fillchars end -- Characters to fill the statuslines, vertical separators and special lines in the window.
-- if has_icons then o.winborder = icons.misc.float_border end

-- Editor.
o.ignorecase = true -- Ignore case in search patterns.
o.smartcase = true -- When used together with `ignorecase` only does case sensitive search when it's specified on pattern.
o.incsearch = true -- While typing a search command, show where the pattern, as it was typed so far, matches.
o.confirm = true -- Confirm to save changes before exiting modified buffer.
o.autowrite = true -- Write the contents of the file, if it has been modified, on each `:next`, `:rewind`, `:last`, `:first`, `:previous`, `:stop`, `:suspend`, `:tag`, `:!`, `:make`, CTRL-] and CTRL-^ command.
o.clipboard = vim.env.SSH_CONNECTION and "" or "unnamedplus" -- Sync with system clipboard (Only set clipboard if not in ssh, to make sure the OSC 52, integration works automatically).
-- o.fileencoding = "utf-8" -- The encoding written to a file.
o.formatexpr = "v:lua.LazyVim.format.formatexpr()"
o.formatoptions = "jcroqlnt" -- tcqj
o.grepformat = "%f:%l:%c:%m" -- Format to recognize for the ":grep" command output.
o.grepprg = "rg --vimgrep" -- Program to use for the |:grep| command.
o.hidden = true -- Does not close file when opening a new one.
o.iskeyword:append({ "_" }) -- Add "_" characters as part of keywords.
o.jumpoptions = "view" -- Preserve view while jumping.
o.mouse = "a" -- Enable mouse support.
o.runtimepath:remove("/usr/share/vim/vimfiles") -- Separate vim plugins from Neovim in case vim still in use.
o.shortmess:append({ W = true, I = true, c = true, C = true })
o.showmatch = true -- When a bracket is inserted, briefly jump to the matching one.
o.spelllang = { "en" } -- Main language for spell checking.
-- o.spell = true -- Enable spell checking by default.
o.splitbelow = true -- Force all horizontal splits to go below current window.
o.splitkeep = "screen" -- The value of this option determines the scroll behavior when opening, closing or resizing horizontal splits.
o.splitright = true -- Force all vertical splits to go to the right of current window.
o.winminwidth = 5 -- Minimum window width.
o.textwidth = 300 -- Maximum width of text that is being inserted. A longer line will be broken after white space to get this width.
o.updatetime = 250 -- If this many milliseconds nothing is typed the swap file will be written to disk.
o.virtualedit = "block" -- Allow cursor to move where there is no text in visual block mode.
o.whichwrap = "bs<>[]hl" -- Which "horizontal" keys are allowed to travel to prev/next line.
o.timeoutlen = vim.g.vscode and 1000 or 0 -- Time in milliseconds to wait for a mapped sequence to complete.
o.sessionoptions = { "buffers", "curdir", "tabpages", "winsize", "help", "globals", "skiprtp", "folds" }
if vim.fn.has("nvim-0.10") == 1 then o.smoothscroll = true end

-- File history.
o.backup = true -- Creates a backup file.
o.undofile = true -- Creates a undo file.
o.swapfile = true -- Creates a swap file.
o.writebackup = true -- Creates a backup file before overwritting a file.
o.updatetime = 200 -- Save swap file and trigger CursorHold>
o.history = 10000 -- Set the amount of commands to be saved in history.
o.undolevels = 10000 -- Maximum number of changes that can be undone.
o.backupdir = vim.fn.stdpath("cache") .. "/backup//" -- Directory to store backup files.
o.undodir = vim.fn.stdpath("cache") .. "/undo//" -- Directory to store undo files.
o.directory = vim.fn.stdpath("cache") .. "/swap//" -- Directory to store swap files.

-- Completion menu.
o.wildmenu = true -- When on, pressing <Tab> on the command-line will open a completion menu.
o.wildmode = "longest,list,full" -- Make wildmenu behave like similar to bash completion.
o.pumblend = 0 -- Pop up menu transparency.
o.pumheight = 15 -- Maximum number of entries in a popup.
o.completeopt = "menuone,noinsert,preview,fuzzy" -- options for completion menu.
o.complete:append(",kspell") -- Enable auto complete with spell checking.

-- Indentation.
o.autoindent = true -- Copy indent from current line when starting a new line.
o.breakindent = true -- Every wrapped line will continue visually indented (same amount of space as the beginning of that line).
o.cindent = true -- Get the amount of indent for line {lnum} according the C indenting rules, as with 'cindent'.
o.shiftround = true -- Round indent to a multiple of 'shiftwidth'.
o.softtabstop = -1 -- Number of spaces that a <Tab> counts for while performing editing operations, like inserting a <Tab> or using <BS> (if negative, shiftwidth value is used).
o.shiftwidth = 0 -- Width for auto indents (if set to 0, tabstop value is used).
o.tabstop = 4 -- Number of columns occupied by a tab.
o.smartindent = true -- Do smart autoindenting when starting a new line.
o.smarttab = true -- When on, a <Tab> in front of a line inserts blanks according to 'shiftwidth'.
o.expandtab = true -- Expand tabs to individual space characters.

-- Folds.
-- o.foldtext = ""
o.foldenable = true
o.foldcolumn = "0" -- When and how to draw the foldcolumn.
o.foldlevel = 99 -- The higher the more folded regions are open. 0 -> all folds are closed, positive -> some folds are closed, very high -> all folds are open.
o.foldlevelstart = 99 -- Sets `foldlevel` when starting to edit another buffer in a window.
-- o.foldmethod = "marker" -- The kind of folding used for the current window.
-- o.foldminlines = 1 -- Sets the number of screen lines above which a fold can be displayed closed.
-- o.foldnestmax = 3 -- Sets the maximum nesting of folds for the "indent" and "syntax" methods.
