local M = {}

---@param header string[]
function M.get(header)
    return {
        width = 45,
        preset = {
            header = (function()
                local logo = ""

                for _, line in ipairs(header) do
                    logo = logo .. "\n" .. line
                end

                return logo
            end)(),
            sections = {
                { section = "header" },
                {
                    icon = I.snacks.keymaps,
                    section = "keys",
                    title = "Keymaps",
                    indent = 2,
                    padding = { 2, 0 },
                },
                {
                    icon = I.snacks.recent_files,
                    title = "Recent Files",
                    section = "recent_files",
                    indent = 2,
                    padding = { 2, 0 },
                },
                {
                    icon = I.snacks.projects,
                    title = "Projects",
                    section = "projects",
                    indent = 2,
                    padding = { 2, 0 },
                },
                {
                    icon = I.snacks.footer,
                    section = "startup",
                },
            },
            keys = {
                Section(
                    I.snacks.new_file,
                    "n",
                    "New File",
                    function() vim.cmd("enew | startinsert") end
                ),
                Section(
                    I.misc.file_explorer,
                    "e",
                    "Open File Explorer",
                    U.toggle_mini_files
                ),
                Section(
                    I.snacks.recent_files,
                    "r",
                    "Recent Files",
                    ":lua Snacks.dashboard.pick('oldfiles')"
                ),
                Section(
                    I.snacks.recent_projects,
                    "p",
                    "Recent Projects",
                    ":lua Snacks.dashboard.pick('projects')"
                ),
                Section(
                    I.snacks.find_files,
                    "f",
                    "Find Files",
                    ":lua Snacks.dashboard.pick('files')"
                ),
                Section(
                    I.snacks.config_files,
                    "c",
                    "Config Files",
                    ":lua Snacks.dashboard.pick('files', {cwd = vim.fn.stdpath('config')})"
                ),
                Section(
                    I.snacks.live_grep,
                    "g",
                    "Live Grep",
                    ":lua Snacks.dashboard.pick('live_grep')"
                ),
                {
                    key = "s",
                    desc = "Restore Session",
                    section = "session",
                    icon = I.snacks.sessions,
                },
                Section(
                    I.lazy.lazy,
                    "l",
                    "Open Lazy.nvim",
                    function() vim.cmd("Lazy") end
                ),
                Section(
                    I.snacks.lazy_extras,
                    "x",
                    "Open LazyExtras",
                    function() vim.cmd("LazyExtras") end
                ),
                Section(
                    I.snacks.mason,
                    "m",
                    "Open Mason",
                    function() vim.cmd("Mason") end
                ),
                Section(
                    I.snacks.quit,
                    "q",
                    "Quit Neovim",
                    function() vim.cmd("qa!") end
                ),
            },
        },
    }
end

return M
