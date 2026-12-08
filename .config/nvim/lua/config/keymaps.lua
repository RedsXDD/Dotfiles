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
delmap("n", "<leader><leader>")
delmap("n", "<leader>:")
delmap("n", "<leader>`")
delmap("n", "<leader>K")
delmap("n", "<leader>l")
delmap("n", "<leader>cm")
delmap("n", "<leader>|")
delmap("n", "<leader>ft")
delmap("n", "<leader>fT")

-- Window splitting.
map({
    "<leader>-",
    "<CMD>vsplit | enew<CR>",
    mode = { "n" },
    noremap = true,
    desc = "Create vertical split.",
    icon = { icon = "", color = "blue" },
})
map({
    "<leader>_",
    "<CMD>split | enew<CR>",
    mode = { "n" },
    noremap = true,
    desc = "Create horizontal split.",
    icon = { icon = "", color = "blue" },
})

-- Clipboard management.
map({
    "<leader>y",
    '"+y',
    mode = { "n", "x" },
    desc = "Copy to primary clipboard.",
    icon = { icon = "", color = "yellow" },
})
map({
    "<leader>p",
    '"+p',
    mode = { "n", "x" },
    desc = "Paste from primary clipboard.",
    icon = { icon = "󰆒", color = "yellow" },
})
map({
    "<leader>P",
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
    "<leader>p",
    mode = "n",
    icon = { icon = "", color = "purple" },
    group = "packages",
    desc = "packages",
})
map({
    "<leader>pm",
    "<CMD>Mason<CR>",
    mode = "n",
    icon = { icon = "", color = "purple" },
    desc = "Mason",
})
map({
    "<leader>pl",
    "<CMD>Lazy<CR>",
    mode = "n",
    desc = "Lazy",
    icon = { icon = "󰒲", color = "blue" },
})
map({
    "<leader>pc",
    "<CMD>Lazy check<CR>",
    mode = "n",
    desc = "Lazy check",
    icon = { icon = "", color = "red" },
})
map({
    "<leader>ps",
    "<CMD>Lazy sync<CR>",
    mode = "n",
    desc = "Lazy sync",
    icon = { icon = "", color = "yellow" },
})
map({
    "<leader>pi",
    "<CMD>Lazy install<CR>",
    mode = "n",
    desc = "Lazy install",
    icon = { icon = "󰇚", color = "green" },
})
map({
    "<leader>pu",
    "<CMD>Lazy update<CR>",
    mode = "n",
    desc = "Lazy update",
    icon = { icon = "󰚰", color = "cyan" },
})
map({
    "<leader>pU",
    "<CMD>MasonUpdate<CR>",
    mode = "n",
    desc = "Mason update",
    icon = { icon = "󰚰", color = "cyan" },
})
map({
    "<leader>px",
    "<CMD>LazyExtras<CR>",
    mode = "n",
    desc = "LazyVim Extras",
    icon = { icon = "", color = "yellow" },
})

Snacks.toggle.option("cursorline", { name = "Cursorline" }):map("<leader>uJ")
Snacks.toggle
    .option("cursorcolumn", { name = "CursorColumn" })
    :map("<leader>uj")

Snacks.toggle({
    name = "Statusline",
    get = function() return vim.o.laststatus > 0 end,
    set = function(state) vim.o.laststatus = state and 3 or 0 end,
}):map("<leader>uu")

Snacks.toggle({
    name = "Newline commenting",
    get = function() return vim.o.formatoptions:match("cro") ~= nil end,
    set = function(state)
        if state then
            vim.opt.formatoptions:append("cro")
        else
            vim.opt.formatoptions:remove("cro")
        end
    end,
}):map("<leader>ur")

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
