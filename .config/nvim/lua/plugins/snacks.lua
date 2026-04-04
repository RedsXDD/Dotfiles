local has_icons, icons = pcall(require, "custom.icons")
if not has_icons then return {} end

local has_utils, utils = pcall(require, "custom.utils")
if not has_utils then return {} end

---@param icon string
---@param key string
---@param desc string
---@param action function|string
local function new_section(icon, key, desc, action) return { icon = icon, key = key, desc = desc, action = action } end

local dashboard = {
    enabled = true,
    width = 45,
    preset = {
        header = (function()
            local logo = ""

            for _, line in ipairs(icons.snacks.header) do
                logo = logo .. "\n" .. line
            end

            return logo
        end)(),
            --stylua: ignore
            keys = {
                new_section(icons.snacks.new_file, "n", "New File", function() vim.cmd("enew | startinsert") end),
                new_section(icons.snacks.quit, "q", "Quit Neovim", function() vim.cmd("qa!") end),
                new_section(icons.snacks.file_explorer, "e", "Open File Explorer", utils.toggle_mini_files),
                new_section(icons.snacks.recent_files, "r", "Recent Files", ":lua Snacks.dashboard.pick('oldfiles')"),
                new_section(icons.snacks.find_files, "f", "Find Files", ":lua Snacks.dashboard.pick('files')"),
                new_section(icons.snacks.config_files, "c", "Config Files", ":lua Snacks.dashboard.pick('files', {cwd = vim.fn.stdpath('config')})"),
                new_section(icons.snacks.live_grep, "g", "Live Grep", ":lua Snacks.dashboard.pick('live_grep')"),
                { icon = icons.snacks.sessions, key = "s", desc = "Restore Session", section = "session" },
                new_section(icons.snacks.lazy, "l", "Open Lazy.nvim", function() vim.cmd("Lazy") end),
                new_section(icons.snacks.lazy_extras, "x", "Open LazyExtras", function() vim.cmd("LazyExtras") end),
                new_section(icons.snacks.mason, "m", "Open Mason", function() vim.cmd("Mason") end),
            },
    },
    sections = {
        { section = "header" },
        { icon = icons.snacks.keymaps, title = "Keymaps", section = "keys", indent = 2, padding = { 2, 0 } },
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
        { icon = icons.snacks.footer, section = "startup" },
    },
}

return {
    "folke/snacks.nvim",
    opts = {
        bigfile = { enabled = true },
        scroll = { enabled = true },
        indent = { enabled = false },
        dashboard = dashboard,
    },
}
