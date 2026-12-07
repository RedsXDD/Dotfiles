local M = {}
local wezterm = require("wezterm")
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
    local mainkey = "k"
    local act = wezterm.action
    config.keys = config.keys or {}
    config.key_tables = config.key_tables or {}
    config.key_tables.ressurect_mode = {
        { key = "Escape", action = "PopKeyTable" },
        {
            key = "w",
            action = callback(
                resurrect.workspace_state.save_workspace_action()
            ),
        },
        {
            key = "W",
            action = callback(resurrect.window_state.save_window_action()),
        },
        {
            key = "t",
            action = callback(resurrect.tab_state.save_tab_action()),
        },
        {
            key = mainkey,
            action = callback(resurrect.fuzzy_loader.restore_action()),
        },
        {
            key = "d",
            action = callback(resurrect.fuzzy_loader.delete_action()),
        },
    }

    table.insert(config.keys, {
        key = mainkey,
        mods = "LEADER",
        action = act.ActivateKeyTable({
            one_shot = false,
            name = "ressurect_mode",
        }),
    })

    -- Enable auto restoration.
    wezterm.on("gui-startup", resurrect.state_manager.resurrect_on_gui_startup)
    resurrect.setup(config, {
        status_bar = false,
        keybindings = false,
    })

    resurrect.state_manager.periodic_save({
        interval_seconds = 300,
        save_workspaces = true,
        save_windows = true,
        save_tabs = true,
    })
end

return M
