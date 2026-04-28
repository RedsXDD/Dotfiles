local has_icons, icons = pcall(require, "config.icons")
if not has_icons then return {} end
icons = icons.get({ "misc", "lazy" })
return {
    install = { colorscheme = {} },
    defaults = {
        lazy = true,
        version = false, -- Always use the latest git commit.
        -- version = "*", -- Try installing the latest stable version for plugins that support semver.
    },
    checker = {
        enabled = true, -- Automatically check for plugin updates.
        notify = false, -- Turn on/off notifications whenever plugin updates are avaliable.
    },
    change_detection = {
        enabled = false, -- Automatically check for config file changes and reload the ui.
        notify = false, -- Turn on/off notifications whenever plugin changes are made.
    },
    ui = {
        backdrop = 50,
        border = icons.misc.border,
        icons = icons.lazy,
        title = " Lazy.nvim ",
    },
    profiling = {
        -- Enables extra stats on the debug tab related to the loader cache.
        -- Additionally gathers stats about all package.loaders
        loader = true,
        -- Track each new require in the Lazy profiling tab
        require = true,
    },
    performance = {
        rtp = {
            disabled_plugins = {
                "2html_plugin",
                "tohtml",
                "getscript",
                "getscriptPlugin",
                "gzip",
                "logipat",
                "netrw",
                "netrwPlugin",
                "netrwSettings",
                "netrwFileHandlers",
                "matchit",
                "tar",
                "tarPlugin",
                "rrhelper",
                "spellfile_plugin",
                "vimball",
                "vimballPlugin",
                "zip",
                "zipPlugin",
                "tutor",
                "rplugin",
                "syntax",
                "synmenu",
                "optwin",
                "compiler",
                "bugreport",
                "ftplugin",
            },
        },
    },
}
