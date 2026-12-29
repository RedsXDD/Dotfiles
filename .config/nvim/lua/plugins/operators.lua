local prefix = "<leader>o"
---@param key string
local function setkey(key) return prefix .. tostring(key) end
return {
    {
        "nguyenvukhang/nvim-toggler",
        event = "LazyFile",
        opts = {
            remove_default_keybinds = true,
        },
        keys = function()
            local mapping = {
                icon = { icon = "󰯎", color = "yellow" },
                {
                    setkey("i"),
                    function()
                        local has_toggler, toggler =
                            pcall(require, "nvim-toggler")
                        if has_toggler then toggler.toggle() end
                    end,
                    desc = "Invert text",
                },
            }

            -- Lazy load keymaps onto which-key.
            LazyVim.on_load("which-key.nvim", function()
                local has_which_key, which_key = pcall(require, "which-key")
                if not has_which_key then return end
                which_key.add(mapping)
            end)

            return mapping
        end,
    },
    {
        "nvim-mini/mini.surround",
        opts = {
            respect_selection_type = true,
            mappings = {
                add = setkey("a"), -- Add surrounding in Normal and Visual modes
                delete = setkey("d"), -- Delete surrounding
                find = setkey("f"), -- Find surrounding (to the right)
                find_left = setkey("F"), -- Find surrounding (to the left)
                highlight = setkey("h"), -- Highlight surrounding
                replace = setkey("r"), -- Replace surrounding
                update_n_lines = setkey("n"), -- Update `n_lines`
            },
        },
        keys = function(_, keys)
            local opts = LazyVim.opts("mini.surround")
            local mappings = {
                { prefix, group = "surround", mode = { "n", "x" } },
                {
                    opts.mappings.add,
                    desc = "Add Surrounding",
                    mode = { "n", "x" },
                },
                { opts.mappings.delete, desc = "Delete Surrounding" },
                { opts.mappings.find, desc = "Find Right Surrounding" },
                { opts.mappings.find_left, desc = "Find Left Surrounding" },
                { opts.mappings.highlight, desc = "Highlight Surrounding" },
                { opts.mappings.replace, desc = "Replace Surrounding" },
                {
                    opts.mappings.update_n_lines,
                    desc = "Update `MiniSurround.config.n_lines`",
                },
            }
            mappings = vim.tbl_filter(
                function(m) return m[1] and #m[1] > 0 end,
                mappings
            )

            -- Lazy load keymaps onto which-key.
            LazyVim.on_load("which-key.nvim", function()
                local has_which_key, which_key = pcall(require, "which-key")
                if not has_which_key then return end
                which_key.add(mappings)
            end)

            return vim.list_extend(mappings, keys)
        end,
    },
    {
        "nvim-mini/mini.splitjoin",
        opts = {
            detect = { separator = "[,;]" },
            mappings = {
                toggle = setkey("o"),
                split = setkey("t"),
                join = setkey("j"),
            },
        },
        keys = function(_, keys)
            local opts = LazyVim.opts("mini.splitjoin")
            local mappings = {
                {
                    prefix,
                    icon = { icon = "", color = "orange" },
                    group = "operators",
                    mode = { "n", "x" },
                },
                {
                    opts.mappings.join,
                    icon = { icon = "", color = "blue" },
                    mode = { "n", "x" },
                    desc = "Join arguments",
                },
                {
                    opts.mappings.split,
                    icon = { icon = "󰃻", color = "blue" },
                    mode = { "n", "x" },
                    desc = "Split arguments",
                },
                {
                    opts.mappings.toggle,
                    mode = { "n", "x" },
                    desc = "Toggle arguments",
                },
            }
            mappings = vim.tbl_filter(
                function(m) return m[1] and #m[1] > 0 end,
                mappings
            )

            -- Lazy load keymaps onto which-key.
            LazyVim.on_load("which-key.nvim", function()
                local has_which_key, which_key = pcall(require, "which-key")
                if not has_which_key then return end
                which_key.add(mappings)
            end)

            return vim.list_extend(mappings, keys)
        end,
    },
    {
        "nvim-mini/mini.operators",
        opts = {
            evaluate = { prefix = setkey("=") },
            exchange = { prefix = setkey("x"), reindent_linewise = true },
            multiply = { prefix = setkey("m") },
            replace = { prefix = setkey("z"), reindent_linewise = true },
            sort = { prefix = setkey("s") },
        },
        keys = function(_, keys)
            local opts = LazyVim.opts("mini.operators")
            local mappings = {
                {
                    prefix,
                    icon = { icon = "", color = "orange" },
                    group = "operators",
                    mode = { "n", "x" },
                },
                {
                    opts.evaluate.prefix,
                    icon = { icon = "󰡱", color = "green" },
                    mode = { "n", "x" },
                    desc = "Evaluate",
                },
                {
                    opts.exchange.prefix,
                    icon = { icon = "󰓡", color = "orange" },
                    mode = { "n", "x" },
                    desc = "Exchange",
                },
                {
                    opts.multiply.prefix,
                    icon = { icon = "󰎂", color = "yellow" },
                    mode = { "n", "x" },
                    desc = "Multiply",
                },
                {
                    opts.replace.prefix,
                    icon = { icon = "󰬲", color = "cyan" },
                    mode = { "n", "x" },
                    desc = "Replace",
                },
                {
                    opts.sort.prefix,
                    icon = { icon = "", color = "cyan" },
                    mode = { "n", "x" },
                    desc = "Sort",
                },
            }
            mappings = vim.tbl_filter(
                function(m) return m[1] and #m[1] > 0 end,
                mappings
            )

            -- Lazy load keymaps onto which-key.
            LazyVim.on_load("which-key.nvim", function()
                local has_which_key, which_key = pcall(require, "which-key")
                if not has_which_key then return end
                which_key.add(mappings)
            end)

            return vim.list_extend(mappings, keys)
        end,
    },
}
