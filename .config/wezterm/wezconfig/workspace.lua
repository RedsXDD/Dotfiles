local M = {}
local C = require("wezconfig.utils.palette").get()

---@param config Config
function M.setup(config)
    local wezterm = require("wezterm")
    local workspace_picker = wezterm.plugin.require(
        "https://github.com/isseii10/workspace-picker.wezterm"
    )

    workspace_picker.setup({
        zoxide_path = "/usr/bin/zoxide",
        labels = {
            workspace = wezterm.nerdfonts.cod_browser,
            zoxide = wezterm.nerdfonts.oct_file_directory_fill,
            current = "<- current",
        },
        colors = {
            workspace_prefix = C.color2,
            zoxide_prefix = C.color4,
            current_indicator = C.color2,
            text = C.foreground,
            path = C.color8,
        },
        keybinds = {
            show_picker = { mods = "LEADER", key = "o" },
            rename_workspace = { mods = "LEADER", key = "O" },
            create_workspace = { mods = "LEADER", key = "C" },
        },
    })

    workspace_picker.apply_to_config(config)
end

return M
