--[[
	-- mode:
	"n" = normal mode.
	"v" = visual mode.
	"x" = visual block mode.
	"i" = insert mode.
	"c" = command mode.
	"t" = terminal mode.
]]

--[[
    Available UI mappings for "Snacks.toggle()"
    - <leader>uH
    - <leader>uk
    - <leader>uK
    - <leader>uM
    - <leader>uo
    - <leader>uO
    - <leader>uP
    - <leader>uq
    - <leader>uQ
    - <leader>ur
    - <leader>uR
    - <leader>uU
    - <leader>uv
    - <leader>uV
    - <leader>uW
    - <leader>uX
    - <leader>uy
    - <leader>uY
]]

local mappings = {}

---@param mapping wk.Spec
local function map(mapping) table.insert(mappings, mapping) end
local delmap = vim.api.nvim_del_keymap

-- Remove some LazyVim default keymaps:
map({ mode = "i", "<C-u>", "<Nop>", desc = "Disable <C-u> on insert mode." })
delmap("n", "<Leader><Leader>")
delmap("n", "<Leader>:")
delmap("n", "<Leader>`")
delmap("n", "<Leader>K")
delmap("n", "<Leader>l")
delmap("n", "<Leader>cm")
delmap("n", "<Leader>|")
delmap("n", "<Leader>ft")
delmap("n", "<Leader>fT")

-- Window splitting.
map({
    "<Leader>-",
    "<CMD>vsplit | enew<CR>",
    mode = { "n" },
    noremap = true,
    desc = "Create vertical split.",
    icon = { icon = "", color = "blue" },
})
map({
    "<Leader>_",
    "<CMD>split | enew<CR>",
    mode = { "n" },
    noremap = true,
    desc = "Create horizontal split.",
    icon = { icon = "", color = "blue" },
})

-- Clipboard management.
map({
    "<Leader>y",
    '"+y',
    mode = { "n", "x" },
    desc = "Copy to primary clipboard.",
    icon = { icon = "", color = "yellow" },
})
map({
    "<Leader>p",
    '"+p',
    mode = { "n", "x" },
    desc = "Paste from primary clipboard.",
    icon = { icon = "󰆒", color = "yellow" },
})
map({
    "<Leader>P",
    '"+P',
    mode = { "n", "x" },
    desc = "Force-Paste from primary clipboard.",
    icon = { icon = "󰆒", color = "yellow" },
})

-- Move currently actively selected split to the left/bottom/top/right.
map({
    "<C-S-Left>",
    "<CMD>wincmd H<CR>",
    mode = "n",
    desc = "Move split window to the left.",
})
map({
    "<C-S-Down>",
    "<CMD>wincmd J<CR>",
    mode = "n",
    desc = "Move split window to the bottom.",
})
map({
    "<C-S-Up>",
    "<CMD>wincmd K<CR>",
    mode = "n",
    desc = "Move split window to the top.",
})
map({
    "<C-S-Right>",
    "<CMD>wincmd L<CR>",
    mode = "n",
    desc = "Move split window to the right.",
})

map({
    "<Leader>p",
    mode = "n",
    icon = { icon = "", color = "purple" },
    group = "packages",
    desc = "packages",
})
map({
    "<Leader>pm",
    "<CMD>Mason<CR>",
    mode = "n",
    icon = { icon = "", color = "purple" },
    desc = "Mason",
})
map({
    "<Leader>pl",
    "<CMD>Lazy<CR>",
    mode = "n",
    desc = "Lazy",
    icon = { icon = "󰒲", color = "blue" },
})
map({
    "<Leader>pc",
    "<CMD>Lazy check<CR>",
    mode = "n",
    desc = "Lazy check",
    icon = { icon = "", color = "red" },
})
map({
    "<Leader>ps",
    "<CMD>Lazy sync<CR>",
    mode = "n",
    desc = "Lazy sync",
    icon = { icon = "", color = "yellow" },
})
map({
    "<Leader>pi",
    "<CMD>Lazy install<CR>",
    mode = "n",
    desc = "Lazy install",
    icon = { icon = "󰇚", color = "green" },
})
map({
    "<Leader>pu",
    "<CMD>Lazy update<CR>",
    mode = "n",
    desc = "Lazy update",
    icon = { icon = "󰚰", color = "cyan" },
})
map({
    "<Leader>pU",
    "<CMD>MasonUpdate<CR>",
    mode = "n",
    desc = "Mason update",
    icon = { icon = "󰚰", color = "cyan" },
})
map({
    "<Leader>px",
    "<CMD>LazyExtras<CR>",
    mode = "n",
    desc = "LazyVim Extras",
    icon = { icon = "", color = "yellow" },
})

Snacks.toggle.option("cursorline", { name = "Cursorline" }):map("<Leader>uJ")
Snacks.toggle
    .option("cursorcolumn", { name = "CursorColumn" })
    :map("<Leader>uj")

Snacks.toggle({
    name = "Statusline",
    get = function() return vim.o.laststatus > 0 end,
    set = function(state) vim.o.laststatus = state and 3 or 0 end,
}):map("<Leader>uu")

-- Lazy load keymaps onto which-key.
LazyVim.on_load("which-key.nvim", function()
    local has_which_key, which_key = pcall(require, "which-key")
    if not has_which_key then return end
    mappings = vim.tbl_filter(
        function(m) return m[1] and #m[1] > 0 end,
        mappings
    )
    which_key.add(mappings)
end)
