local M = {}

---@param choosen_header string
function M.get(choosen_header)
    return {
        width = 50,
        sections = {
            { section = "header" },
            {
                section = "keys",
                title = "Keymaps",
                pane = 2,
                indent = 2,
                padding = { 2, 0 },
                icon = I.snacks.keymaps,
            },
            {
                title = "Recent Files",
                section = "recent_files",
                height = 5,
                pane = 2,
                indent = 2,
                padding = { 2, 0 },
                icon = I.snacks.recent_files,
            },
            {
                title = "Projects",
                section = "projects",
                height = 5,
                pane = 2,
                indent = 2,
                padding = { 2, 0 },
                icon = I.snacks.projects,
            },
            {
                title = "Git Status",
                section = "terminal",
                cmd = "git status --short --branch --renames",
                enabled = function() return Snacks.git.get_root() ~= nil end,
                pane = 2,
                height = 5,
                padding = 1,
                ttl = 5 * 60,
                indent = 3,
                icon = I.misc.branch,
            },
            {
                section = "startup",
                icon = I.snacks.footer,
            },
        },
        preset = {
            header = table.concat(Header:get(choosen_header), "\n"),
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
