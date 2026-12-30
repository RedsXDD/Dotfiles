-- HACK: Inform LuaLS that `vis` is injected at runtime
require("vis")
---@type any
_G.vis = _G.vis

local plug = require("plugins/vis-plug")
local format = plug.plugins.format or { options = {} }
format.options.on_save = true

local function find_gitroot_config(filename, fallback)
    local filepath = vis.win.file.path
    if not filepath then return fallback end

    -- Escape single quotes to prevent shell injection
    local dir = filepath:match("(.*/)") or "."
    local safe_dir = dir:gsub("'", "'\\''")
    local handle = io.popen(
        "cd '" .. safe_dir .. "' && git rev-parse --show-toplevel 2>/dev/null"
    )

    if not handle then return fallback end
    local root = handle:read("*l")
    handle:close()

    if not root then return fallback end
    local config_path = root .. "/" .. filename

    -- Check if the file actually exists
    local file = io.open(config_path, "r")
    if not file then return fallback end

    file:close()
    return config_path
end

local config_home = os.getenv("XDG_CONFIG_HOME")
    or os.getenv("HOME") .. "/.config"

format.formatters.c = format.stdio_formatter(function()
    local fallback = config_home .. "/vis/config/.clang-format"
    local config_path = find_gitroot_config(".clang-format", fallback)
    return "clang-format --style=file:" .. config_path
end)

format.formatters.lua = format.stdio_formatter(function()
    local fallback = config_home .. "/vis/stylua.toml"
    local config_path = find_gitroot_config("stylua.toml", fallback)
    return "stylua -f " .. config_path .. " -"
end)

vis.events.subscribe(vis.events.INIT, function()
    vis:map(vis.modes.NORMAL, "=", function()
        local formatter = format.pick(vis.win)
        if formatter then format.apply(vis.win.file.path) end
    end)
end)
