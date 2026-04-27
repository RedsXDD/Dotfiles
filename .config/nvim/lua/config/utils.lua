local M = {}
local mappings = {}

---@param chdir boolean?
function M.toggle_mini_files(chdir)
    -- Prevent `require` from loading local files.
    local old_cwd = vim.uv.cwd()
    vim.fn.chdir("/tmp")
    local has_minifiles, files = pcall(require, "mini.files")
    if not has_minifiles then
        vim.notify("Mini.files could not be found.", vim.log.levels.ERROR)
        return
    end

    ---@diagnostic disable-next-line: param-type-mismatch
    vim.fn.chdir(old_cwd)

    local filepath = old_cwd
    if type(chdir) == "boolean" and chdir == true then filepath = vim.api.nvim_buf_get_name(0) end

    if not files.close() then files.open(filepath, true) end
end

---@class MapOpts
---@field desc string
---@field func string|function?
---@field group string?
---@field icon string|wk.Icon?
---@field keys string
---@field modes string|table?
---@field vimopts table?

---@param opts MapOpts
function M.map(opts)
    opts = opts or {}
    if not opts.modes then opts.modes = { "n" } end
    if type(opts.modes) == "string" then
        local result = {}
        local str = opts.modes
        for i = 1, #str do
            if str ~= nil then
                ---@cast str string
                result[i] = str:sub(i, i)
            end
        end
        opts.modes = result
    end

    if not opts.group then
        opts.vimopts = vim.tbl_deep_extend("force", { desc = "" .. opts.desc }, { noremap = true }, opts.vimopts or {})
        vim.keymap.set(opts.modes, opts.keys, opts.func, opts.vimopts)
    end

    table.insert(mappings, {
        opts.keys,
        opts.func,
        icon = opts.icon or "",
        group = opts.group,
        desc = "" .. opts.desc,
        mode = opts.modes,
    })
end

---@param keys string
---@param desc string
function M.center_map(keys, desc)
    vim.keymap.set("n", keys, keys .. "<CMD>norm! zvzz<CR>", { noremap = true, silent = true, desc = "" .. desc })
end

---@param modes string|table
---@param keys string
function M.delmap(modes, keys)
    if type(modes) == "string" then
        modes = modes == "" and "n" or modes
        pcall(vim.api.nvim_del_keymap, modes, keys)
        return
    end

    if type(modes) ~= "table" then return end
    for _, mode in pairs(modes) do
        mode = mode == "" and "n" or mode
        pcall(vim.api.nvim_del_keymap, mode, keys)
    end
end

-- Lazy load keymaps onto which-key.
LazyVim.on_load("which-key.nvim", function()
    local has_which_key, which_key = pcall(require, "which-key")
    if not has_which_key then return end
    mappings = vim.tbl_filter(function(m) return m[1] and #m[1] > 0 end, mappings)
    which_key.add(mappings)
end)

return M
