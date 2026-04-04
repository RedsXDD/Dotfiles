local M = {}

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

---@param modes string|table
---@param keys string
---@param func string|function
---@param desc string
---@param opts table?
function M.map(modes, keys, func, desc, opts)
    modes = modes == "" and "n" or modes
    opts = vim.tbl_deep_extend("force", { desc = "" .. desc }, opts or {}, { noremap = true })
    vim.keymap.set(modes, keys, func, opts)
end

---@param keys string
---@param desc string
function M.center_map(keys, desc)
    -- The cursor centering will only occur when cursor animations are not enabled.
    vim.keymap.set("n", keys, function()
        if vim.g.snack_animate == true then
            vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes(keys, true, false, true), "n", false)
            return
        end

        vim.api.nvim_feedkeys(
            vim.api.nvim_replace_termcodes(keys .. "<CMD>norm! zvzz<CR>", true, false, true),
            "n",
            false
        )
    end, { noremap = true, silent = true, desc = "" .. desc })
end

return M
