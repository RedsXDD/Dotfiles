local icons = ConfigUtils.icons
-- local indent_hl = nil
local indent_hl = {
    "SnacksIndent1",
    "SnacksIndent2",
    "SnacksIndent3",
    "SnacksIndent4",
    "SnacksIndent5",
    "SnacksIndent6",
    "SnacksIndent7",
    "SnacksIndent8",
}

---@param icon string
---@param key string
---@param desc string
---@param action function|string
---@return snacks.dashboard.Item
local function new_section(icon, key, desc, action)
    return { icon = icon, key = key, desc = desc, action = action }
end

return {
    "folke/snacks.nvim",
    opts = {
        dashboard = {
            width = 45,
            preset = {
                header = (function()
                    local logo = ""

                    for _, line in ipairs(icons.snacks.header) do
                        logo = logo .. "\n" .. line
                    end

                    return logo
                end)(),
                keys = {
                    new_section(
                        icons.snacks.new_file,
                        "n",
                        "New File",
                        function() vim.cmd("enew | startinsert") end
                    ),
                    new_section(
                        icons.misc.file_explorer,
                        "e",
                        "Open File Explorer",
                        ConfigUtils.toggle_mini_files
                    ),
                    new_section(
                        icons.snacks.recent_files,
                        "r",
                        "Recent Files",
                        ":lua Snacks.dashboard.pick('oldfiles')"
                    ),
                    new_section(
                        icons.snacks.recent_projects,
                        "p",
                        "Recent Projects",
                        ":lua Snacks.dashboard.pick('projects')"
                    ),
                    new_section(
                        icons.snacks.find_files,
                        "f",
                        "Find Files",
                        ":lua Snacks.dashboard.pick('files')"
                    ),
                    new_section(
                        icons.snacks.config_files,
                        "c",
                        "Config Files",
                        ":lua Snacks.dashboard.pick('files', {cwd = vim.fn.stdpath('config')})"
                    ),
                    new_section(
                        icons.snacks.live_grep,
                        "g",
                        "Live Grep",
                        ":lua Snacks.dashboard.pick('live_grep')"
                    ),
                    {
                        key = "s",
                        desc = "Restore Session",
                        section = "session",
                        icon = icons.snacks.sessions,
                    },
                    new_section(
                        icons.lazy.lazy,
                        "l",
                        "Open Lazy.nvim",
                        function() vim.cmd("Lazy") end
                    ),
                    new_section(
                        icons.snacks.lazy_extras,
                        "x",
                        "Open LazyExtras",
                        function() vim.cmd("LazyExtras") end
                    ),
                    new_section(
                        icons.snacks.mason,
                        "m",
                        "Open Mason",
                        function() vim.cmd("Mason") end
                    ),
                    new_section(
                        icons.snacks.quit,
                        "q",
                        "Quit Neovim",
                        function() vim.cmd("qa!") end
                    ),
                },
            },
            sections = {
                { section = "header" },
                {
                    icon = icons.snacks.keymaps,
                    section = "keys",
                    title = "Keymaps",
                    indent = 2,
                    padding = { 2, 0 },
                },
                {
                    icon = icons.snacks.recent_files,
                    title = "Recent Files",
                    section = "recent_files",
                    indent = 2,
                    padding = { 2, 0 },
                },
                {
                    icon = icons.snacks.projects,
                    title = "Projects",
                    section = "projects",
                    indent = 2,
                    padding = { 2, 0 },
                },
                {
                    icon = icons.snacks.footer,
                    section = "startup",
                },
            },
        },
        picker = {
            sources = {
                files = {
                    hidden = true,
                },
                explorer = {
                    hidden = true,
                },
            },
        },
        indent = {
            hl = indent_hl,
            char = icons.misc.indent,
            scope = {
                enabled = true,
                hl = indent_hl,
                char = icons.misc.indent,
            },
            chunk = {
                enabled = false,
                hl = indent_hl,
                char = {
                    corner_top = icons.snacks.corner_top,
                    corner_bottom = icons.snacks.corner_bottom,
                    horizontal = icons.snacks.indent_horizontal,
                    vertical = icons.misc.indent,
                    arrow = ">",
                },
            },
        },
    },
    keys = function(_, keys)
        local mappings = {
            {
                "<Leader>t",
                group = "terminal",
                mode = { "n", "x" },
            },
            {
                "<Leader>tT",
                function() Snacks.terminal() end,
                desc = "Terminal (cwd)",
                mode = { "n", "x" },
            },
            {
                "<Leader>tt",
                function() Snacks.terminal(nil, { cwd = LazyVim.root() }) end,
                desc = "Terminal (Root Dir)",
                mode = { "n", "x" },
            },
            {
                "<Leader>tl",
                function() Snacks.terminal("lua") end,
                desc = "Terminal (lua)",
                mode = { "n", "x" },
            },
            {
                "<Leader>tp",
                function() Snacks.terminal("python") end,
                desc = "Terminal (python)",
                mode = { "n", "x" },
            },
            {
                "<Leader>tn",
                function() Snacks.terminal("node") end,
                desc = "Terminal (node)",
                mode = { "n", "x" },
            },
            {
                "<Leader>tb",
                function() Snacks.terminal("btm") end,
                desc = "Terminal (btm)",
                mode = { "n", "x" },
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
}
