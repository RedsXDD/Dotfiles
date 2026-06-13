return {
    "nguyenvukhang/nvim-toggler",
    event = "LazyFile",
    opts = {
        remove_default_keybinds = true,
    },
    keys = function()
        local mapping = {
            {
                "<Leader>oi",
                function()
                    local has_toggler, toggler = pcall(require, "nvim-toggler")
                    if has_toggler then toggler.toggle() end
                end,
                desc = "Invert text",
            },
        }

        -- Lazy load keymaps onto which-key.
        LazyVim.on_load("which-key.nvim", function()
            local has_which_key, which_key = pcall(require, "which-key")
            if not has_which_key then return end
            mapping.icon = { icon = "󰯎", color = "yellow" }
            which_key.add(mapping)
        end)

        return mapping
    end,
}
