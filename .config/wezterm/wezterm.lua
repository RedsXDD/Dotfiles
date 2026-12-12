local config --[[@class Config]] = {}
local wezterm = require("wezterm")
if wezterm.config_builder then config = wezterm.config_builder() end

local function errmsg(path, module)
    wezterm.log_error(
        string.format(
            "Failed to load lua configuration module: %s\n%s",
            path,
            module
        )
    )
end

-- PERF: Recursively load all configuration files.
local xdg_config_dir = "" .. os.getenv("XDG_CONFIG_HOME")
    or os.getenv("HOME") .. "/.config"
local wezterm_configdir = xdg_config_dir .. "/wezterm/wezconfig"

local files = io.popen(
    string.format(
        "find -L '%s' -maxdepth 1 -name '*.lua' -type f -exec basename {} .lua \\; | sort",
        wezterm_configdir
    )
)
assert(files, "Couldn't find wezterm's configuration files!")

local did_init = false
for path in files:lines() do
    local ok, module

    -- init.lua should always be the first module to be loaded.
    if not did_init then
        ok, module = pcall(require, "wezconfig")
        did_init = true
        goto check_module_loaded
    end

    if path ~= "init" then
        ok, module = pcall(require, "wezconfig." .. path)
    end

    ::check_module_loaded::
    if not ok then
        errmsg(path, module)
        goto continue
    end

    -- HACK: we pass the config table directly to all setup() calls
    -- so that the same table can be modified over and over.
    if module.setup and type(module.setup) == "function" then
        module.setup(config)
    end
    ::continue::
end
files:close()

local ok, module = pcall(require, "wezconfig.keybinds")
if not ok then
    errmsg("keybinds", module)
else
    module.setup(config)
end

return config
