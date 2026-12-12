local M = { keys = {} }
local Keybind = require("hyconfig.utils.keybind")

-- HACK: Having to press `CapsLock` all the time is just dumb.
_G.Modkeys = {
    super = "SUPER",
    shift = "SHIFT",
    ctrl = "CTRL",
    alt = "ALT",
}

-- PERF: Recursively load all keybind files.
local xdg_config_dir = "" .. os.getenv("XDG_CONFIG_HOME")
    or os.getenv("HOME") .. "/.config"
local keybinds_configdir = xdg_config_dir .. "/hypr/hyconfig/keybinds"

local files = io.popen(
    string.format(
        "find -L '%s' -maxdepth 1 -name '*.lua' -type f -not -path '%s' -exec basename {} .lua \\; | sort",
        keybinds_configdir,
        keybinds_configdir .. "/init.lua"
    )
)

assert(files, "Couldn't find hyprland's keybind configuration files!")
for path in files:lines() do
    assert(
        path ~= "init",
        "Recalling keybinds module will cause a stack overflow!"
    )

    local ok, err
    if path ~= "init" then
        ok, err = pcall(require, "hyconfig.keybinds." .. path)
    end

    if not ok then
        hl.notification.create({
            text = "Hyprland: " .. path .. "\n" .. tostring(err),
            icon = "warning",
            timeout = 8000,
        })
        goto continue
    end

    for k, v in pairs(err) do
        if type(k) == "string" then
            assert(
                v["submaps"] ~= nil,
                string.format(
                    "Expected to have a submap definition for '%s' keybinding.",
                    tostring(k)
                )
            )
            M.keys[k] = v
        else
            assert(
                type(v) == "table",
                string.format(
                    "Expected table for keybind definition of file '%s', got '%s'",
                    tostring(path),
                    type(k)
                )
            )
            table.insert(M.keys, v)
        end
    end

    ::continue::
end
files:close()

-- PERF: Main for loop that sets all keybinds from M.keys table.
for name, keybind in pairs(M.keys) do
    local bind = Keybind.format_keybind(keybind[1])

    --[[
    --  HACK:
    --  Submappings are defined as:
    --  M.keys = {
    --      somesubmap = { ... }, <- type() detects these as "string".
    --  }
    --  While regular keybinds are defined with:
    --  M.keys = {
    --      { { keys ... }, dispatch ..., opts = { ...} },
    --      { { keys ... }, dispatch ..., opts = { ...} },
    --      { { keys ... }, dispatch ..., opts = { ...} },
    --  }
    --  So we can filter out which are and which aren't submappings by
    --  using the type(...) == "string" test.
    --]]
    if type(name) == "string" then
        Keybind.set_submap({
            name = name,
            activation_bind = bind,
            submaps = keybind.submaps,
        })
    else
        Keybind.set_keybind({
            bind = bind,
            dispatch = keybind[2] --[[@as HL.Dispatcher]],
            opts = keybind.opts or {},
        })
    end
end
