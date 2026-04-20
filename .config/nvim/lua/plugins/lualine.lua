return {
    "nvim-lualine/lualine.nvim",
    opts = function(_, lazyvim_opts)
        local has_icons, icons = pcall(require, "config.icons")
        if not has_icons then return lazyvim_opts end
        local is_tty = vim.env.DISPLAY == nil

        local location_fn = function() return "ln:" .. "%l" .. " " .. "cl:" .. "%v" end
        local normal_sections = {
            lualine_a = {
                { "mode", separator = { left = "", right = "" }, padding = { left = 0, right = 0 } },
            },
            lualine_y = {
                "encoding",
                { "fileformat", icons_enabled = false },
                { "progress" },
            },
            lualine_z = {
                {
                    location_fn,
                    separator = { left = "", right = "" },
                    padding = { left = 0, right = 0 },
                },
            },
        }

        local tty_sections = {
            lualine_a = {
                "mode",
            },
            lualine_y = {
                "encoding",
                "fileformat",
                "progress",
            },
            lualine_z = {
                location_fn,
            },
        }

        local global_cfg = {
            sections = {
                lualine_b = {
                    "filetype",
                    "filesize",
                    "filename",
                },
                lualine_c = {
                    "branch",
                    {
                        "diff",
                        symbols = {
                            added = icons.git.added,
                            modified = icons.git.modified,
                            removed = icons.git.removed,
                        },
                        diff_color = {
                            added = "LuaLineDiffAdd",
                            modified = "LuaLineDiffChange",
                            removed = "LuaLineDiffDelete",
                        },
                        source = function()
                            local summary = vim.b.minidiff_summary
                            if summary then
                                return {
                                    added = summary.add,
                                    modified = summary.change,
                                    removed = summary.delete,
                                }
                            end
                        end,
                    },
                    {
                        "diagnostics",
                        symbols = {
                            error = icons.diagnostics.Error,
                            warn = icons.diagnostics.Warn,
                            info = icons.diagnostics.Info,
                            hint = icons.diagnostics.Hint,
                        },
                    },
                },
                lualine_x = {
                    (function()
                        local status = require("snacks").profiler.status()
                        status.color = "LuaLineSnacksProfiler"
                        return status
                    end)(),
                    {
                        ---@diagnostic disable-next-line: undefined-field
                        function() return require("noice").api.status.command.get() end,
                        ---@diagnostic disable-next-line: undefined-field
                        cond = function() return package.loaded["noice"] and require("noice").api.status.command.has() end,
                        color = "LuaLineNoiceKeys",
                    },
                    {
                        ---@diagnostic disable-next-line: undefined-field
                        function() return require("noice").api.status.mode.get() end,
                        ---@diagnostic disable-next-line: undefined-field
                        cond = function() return package.loaded["noice"] and require("noice").api.status.mode.has() end,
                        color = "LuaLineNoiceKeys",
                    },
                    {
                        ---@diagnostic disable-next-line: undefined-field
                        function() return icons.dap.debug .. require("dap").status() end,
                        cond = function() return package.loaded["dap"] and require("dap").status() ~= "" end,
                        color = "LuaLineDap",
                    },
                    {
                        require("lazy.status").updates,
                        cond = require("lazy.status").has_updates,
                        color = "LuaLineLazyUpdates",
                    },
                },
            },
        }

        local options = {
            icons_enabled = true,
            always_divide_middle = true,
            component_separators = "|",
            section_separators = { left = "", right = "" },
        }

        if is_tty then
            options.icons_enabled = false
            options.section_separators = ""
        end

        local config = {
            options = options,
            sections = is_tty and tty_sections or normal_sections,
        }

        return vim.tbl_deep_extend(
            "force",
            lazyvim_opts,
            config,
            { sections = vim.tbl_deep_extend("force", global_cfg, config.sections) }
        )
    end,
}
