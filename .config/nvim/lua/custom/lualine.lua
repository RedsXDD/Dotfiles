local M = {}

---@param opts table
function M.setup(opts)
    local has_icons, icons = pcall(require, "custom.icons")
    if not has_icons then return {} end

    local location_fn = function() return "ln:" .. "%l" .. " " .. "cl:" .. "%v" end

    local config = {
        options = {
            theme = "neopywal",
            icons_enabled = true,
            always_divide_middle = true,
            component_separators = "|",
        },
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

    local norm_theme = {
        options = {
            section_separators = { left = "", right = "" },
        },
        sections = {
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
        },
    }

    local tty_theme = {
        options = {
            icons_enabled = false,
            section_separators = "",
        },
        sections = {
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
        },
    }

    -- Use different themes if Neovim is being ran on a TTY enviroment or not.
    return vim.tbl_deep_extend("force", opts, config, vim.env.DISPLAY ~= nil and norm_theme or tty_theme)
end

return M
