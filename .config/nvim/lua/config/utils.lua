local M = {}
M.is_tty = vim.env.DISPLAY == nil
M.colorscheme = {
    main = "neopywal-dark",
    normal = "habamax",
    tty = "desert",
}

---@param chdir boolean?
function M.toggle_mini_files(chdir)
    if not LazyVim.has("mini.files") then return end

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
    if type(chdir) == "boolean" and chdir then
        filepath = vim.api.nvim_buf_get_name(0)
        filepath = filepath ~= "" and filepath or nil
    end

    if not files.close() then files.open(filepath, true) end
end

return M
