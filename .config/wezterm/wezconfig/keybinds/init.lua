local wezterm = require("wezterm")
local M = {}

---@param config Config
function M.setup(config)
    config.disable_default_key_bindings = true
    config.keys = config.keys or {}
    config.key_tables = config.key_tables or {}
    config.leader = {
        key = string.lower(Wezconfig.leader_key),
        mods = "CTRL",
        timeout_milliseconds = 2000,
    }

    table.insert(config.keys, {
        key = string.lower(Wezconfig.leader_key),
        mods = "LEADER|CTRL",
        action = wezterm.action.SendKey({
            key = string.lower(Wezconfig.leader_key),
            mods = "CTRL",
        }),
    })

    local xdg_config_dir = "" .. os.getenv("XDG_CONFIG_HOME")
        or os.getenv("HOME") .. "/.config"
    local keybinds_configdir = xdg_config_dir .. "/wezterm/wezconfig/keybinds"

    local files = io.popen(
        string.format(
            "find -L '%s' -maxdepth 1 -name '*.lua' -type f -not -path '%s' -exec basename {} .lua \\; | sort",
            keybinds_configdir,
            keybinds_configdir .. "/init.lua"
        )
    )
    assert(files, "Couldn't find wezterm's keybind configuration files!")

    for path in files:lines() do
        assert(
            path ~= "init",
            "Recalling keybinds module will cause a stack overflow!"
        )

        local ok, module
        if path ~= "init" then
            ok, module = pcall(require, "wezconfig.keybinds." .. path)
        end

        if not ok then
            wezterm.log_error(
                "Failed to load keybind module "
                    .. path
                    .. "\n"
                    .. tostring(module)
            )
            goto continue
        end

        for event, callback in pairs(module.events or {}) do
            assert(type(callback) == "function")
            wezterm.on(event, callback)
        end

        local keys
        if module.setup and type(module.setup) == "function" then
            keys = module.setup(config)
        end

        assert(
            keys and type(keys) == "table",
            string.format(
                "Expected return type of `wezconfig.keys.%s` to be `table`, but got `%s`",
                path,
                type(keys)
            )
        )

        for _, key in pairs(keys) do
            assert(
                key and type(key) == "table",
                string.format(
                    "Expected `key` configuration of type `table`, but got `%s`",
                    type(key)
                )
            )
            table.insert(config.keys, key)
        end
        ::continue::
    end
    files:close()
end

return M
