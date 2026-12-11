local M = {}
local C = require("wezconfig.utils.palette").get()

local wezterm = require("wezterm")
local act = wezterm.action

local workspace_picker = wezterm.plugin.require(
    "https://github.com/isseii10/workspace-picker.wezterm"
)

local resurrect =
    wezterm.plugin.require("https://github.com/StephenGemin/resurrect.wezterm")

---@param fn Action
---@return { EmitEvent: string } event
local function callback(fn)
    return wezterm.action_callback(function(window, pane)
        window:perform_action("PopKeyTable", pane)
        window:perform_action(fn, pane)
    end)
end

---@param config Config
function M.setup(config)
    config.keys = config.keys or {}
    config.key_tables = config.key_tables or {}
    config.key_tables.session_mode = {
        { key = "Escape", action = "PopKeyTable" },
        {
            key = "w",
            action = callback(
                resurrect.workspace_state.save_workspace_action()
            ),
        },
        {
            key = "s",
            action = callback(resurrect.window_state.save_window_action()),
        },
        {
            key = "t",
            action = callback(resurrect.tab_state.save_tab_action()),
        },
        {
            key = "r",
            action = callback(resurrect.fuzzy_loader.restore_action()),
        },
        {
            key = "d",
            action = callback(resurrect.fuzzy_loader.delete_action()),
        },
        {
            key = "i",
            action = callback(workspace_picker.rename_workspace()),
        },
        {
            key = "c",
            action = callback(workspace_picker.create_workspace_manually()),
        },
        {
            key = "o",
            action = wezterm.action_callback(function(window, pane)
                workspace_picker.show_workspace_selector(window, pane)
                window:perform_action("PopKeyTable", pane)
            end),
        },
    }

    -- Enable auto restoration.
    if Wezconfig.enable_auto_restoration then
        wezterm.on(
            "gui-startup",
            resurrect.state_manager.resurrect_on_gui_startup
        )
        resurrect.setup(config, {
            status_bar = false,
            keybindings = false,
        })
    end

    resurrect.state_manager.periodic_save({
        interval_seconds = 300,
        save_workspaces = true,
        save_windows = true,
        save_tabs = true,
    })

    workspace_picker.setup({
        keybinds = nil,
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
    })

    table.insert(config.keys, {
        key = "o",
        mods = "LEADER",
        action = act.ActivateKeyTable({
            one_shot = false,
            name = "session_mode",
        }),
    })
end

return M
