local function peekfolds_or_hover()
    local winid
    local has_ufo, ufo = pcall(require, "ufo")
    if not has_ufo then goto fallback end

    winid = ufo.peekFoldedLinesUnderCursor()
    if not winid then goto fallback end

    do
        local bufnr = vim.api.nvim_win_get_buf(winid)
        local keys = { "a", "i", "o", "A", "I", "O", "gd", "gr" }
        for _, k in ipairs(keys) do
            -- Add a prefix key to fire `trace` action,
            -- if Neovim is 0.8.0 before, remap yourself.
            vim.keymap.set("n", k, "<CR>" .. k, { noremap = false, buffer = bufnr })
        end
        return
    end

    ::fallback::
    return vim.lsp.buf.hover()
end

return {
    "neovim/nvim-lspconfig",
    opts = {
        servers = {
            ["*"] = {
                keys = {
                    { "K", function() peekfolds_or_hover() end, desc = "Hover" },
                },
            },
        },
    },
}
