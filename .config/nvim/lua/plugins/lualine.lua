return {
    "nvim-lualine/lualine.nvim",
    opts = function(_, opts)
        local has_icons, icons = pcall(require, "config.icons")
        if not has_icons then return opts end
        icons = icons.get({ "misc", "git", "diagnostics" })

        local is_tty = vim.env.DISPLAY == nil
        local padding = not is_tty and 0 or 1
        local location_fn = function() return "ln:" .. "%l" .. " cl:" .. "%v" end

        local function getfg_fromhl(group, prop)
            prop = prop or "fg"
            group = type(group) == "table" and group or { group }
            ---@cast group string[]
            for _, g in ipairs(group) do
                local hl = vim.api.nvim_get_hl(0, { name = g, link = false, create = false })
                if hl[prop] then return string.format("#%06x", hl[prop]) end
            end
        end

        opts.options = vim.tbl_deep_extend("force", opts.options, {
            icons_enabled = not is_tty,
            always_divide_middle = true,
            component_separators = "|",
            section_separators = is_tty and "" or { left = "", right = "" },
        })

        opts.sections = {
            lualine_a = {
                {
                    "mode",
                    padding = { left = padding, right = padding },
                    separator = is_tty and "" or { left = "", right = "" },
                },
            },
            lualine_b = {
                {
                    "branch",
                    icons_enabled = not is_tty,
                    separator = { left = "", right = is_tty and "" or "" },
                    padding = { left = 1, right = padding },
                },
                {
                    "diagnostics",
                    separator = "",
                    padding = { left = is_tty and 0 or 1, right = padding },
                    symbols = {
                        error = icons.diagnostics.Error,
                        warn = icons.diagnostics.Warn,
                        info = icons.diagnostics.Info,
                        hint = icons.diagnostics.Hint,
                    },
                },
                {
                    "diff",
                    padding = { left = is_tty and 0 or 1, right = padding },
                    symbols = { added = icons.git.added, modified = icons.git.modified, removed = icons.git.removed },
                    source = function()
                        local summary = vim.b.minidiff_summary
                        local gitsigns = vim.b.gitsigns_status_dict
                        if summary then
                            return { added = summary.add, modified = summary.change, removed = summary.delete }
                        elseif gitsigns then
                            return { added = gitsigns.added, modified = gitsigns.changed, removed = gitsigns.removed }
                        end
                    end,
                },
            },
            lualine_c = {
                LazyVim.lualine.root_dir({ icon = icons.misc.directory_icon:gsub(" ", "") }),
                {
                    "filetype",
                    icons_enabled = not is_tty,
                    icon_only = true,
                    separator = not is_tty and "" or "|",
                    padding = { left = 1, right = padding },
                },
                {
                    LazyVim.lualine.pretty_path({
                        directory_hl = "Normal",
                        filename_hl = "Normal",
                    }),
                    padding = { left = padding, right = 1 },
                },
            },
            lualine_x = {
                (function()
                    local status = require("snacks").profiler.status()
                    status.color = function() return { fg = getfg_fromhl("Statement") } end
                    return status
                end)(),
                {
                    ---@diagnostic disable-next-line: undefined-field
                    function() return require("noice").api.status.command.get() end,
                    ---@diagnostic disable-next-line: undefined-field
                    cond = function() return package.loaded["noice"] and require("noice").api.status.command.has() end,
                    color = function() return { fg = getfg_fromhl("Statement") } end,
                },
                {
                    ---@diagnostic disable-next-line: undefined-field
                    function() return require("noice").api.status.mode.get() end,
                    ---@diagnostic disable-next-line: undefined-field
                    cond = function() return package.loaded["noice"] and require("noice").api.status.mode.has() end,
                    color = function() return { fg = getfg_fromhl("Constant") } end,
                },
                {
                    ---@diagnostic disable-next-line: undefined-field
                    function() return not is_tty and "  " or "" .. require("dap").status() end,
                    cond = function() return package.loaded["dap"] and require("dap").status() ~= "" end,
                    color = function() return { fg = getfg_fromhl("Debug") } end,
                },
                {
                    require("lazy.status").updates,
                    cond = require("lazy.status").has_updates,
                    color = function() return { fg = getfg_fromhl("Special") } end,
                },
            },
            lualine_y = {
                { "encoding", padding = { left = padding, right = 1 } },
                { "fileformat", icons_enabled = false },
                { "progress" },
            },
            lualine_z = {
                {
                    location_fn,
                    padding = { left = padding, right = padding },
                    separator = is_tty and "" or { left = "", right = "" },
                },
            },
        }

        return opts
    end,
}
