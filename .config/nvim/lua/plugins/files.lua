return {
    "nvim-mini/mini.files",
    keys = {
        {
            "<leader>fm",
            function()
                local has_utils, utils = pcall(require, "config.utils")
                if not has_utils then return end
                utils.toggle_mini_files(true)
            end,
            desc = "Open mini.files (Directory of Current File)",
        },
        {
            "<leader>fM",
            function()
                local has_utils, utils = pcall(require, "config.utils")
                if not has_utils then return end
                utils.toggle_mini_files()
            end,
            desc = "Open mini.files (cwd)",
        },
    },
    opts = function(_, opts)
        local has_icons, icons = pcall(require, "config.icons")
        if not has_icons then return opts end
        icons = icons.get("misc")

        -- Window options.
        vim.api.nvim_create_autocmd("User", {
            pattern = "MiniFilesWindowOpen",
            callback = function(args)
                local win_id = args.data.win_id
                -- vim.wo[win_id].winblend = 90 -- Window opacity.
                vim.api.nvim_win_set_config(win_id, { border = icons.float_border })
            end,
        })

        opts.options.permanent_delete = false
        opts.content = {
            prefix = function(fs_entry)
                local directory_icon = icons.directory_icon
                if fs_entry.fs_type == "directory" then return directory_icon, "MiniFilesDirectory" end
                return require("mini.files").default_prefix(fs_entry)
            end,
        }

        opts.windows = {
            max_number = math.huge, -- Maximum number of windows to show side by side.
            preview = true, -- Whether to show preview of file/directory under cursor.
            width_focus = 25, -- Width of focused window.
            width_nofocus = 15, -- Width of non-focused window.
            width_preview = 120, -- Width of preview window.
        }

        opts.mappings = {
            close = "q",
            go_in = "l",
            go_in_plus = "<CR>", -- Close explorer after opening file.
            go_out = "h",
            go_out_plus = "",
            reset = "<BS>",
            reveal_cwd = "@",
            show_help = "?",
            synchronize = "=",
            trim_left = "<",
            trim_right = ">",

            -- NOTE: These are from LazyVim.
            toggle_hidden = "g.",
            change_cwd = "gc",
            go_in_vertical = "-",
            go_in_horizontal = "_",
            go_in_vertical_plus = "<C-w>-",
            go_in_horizontal_plus = "<C-w>_",
        }

        return opts
    end,
}
