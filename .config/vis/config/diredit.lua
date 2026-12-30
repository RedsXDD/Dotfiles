-- HACK: Inform LuaLS that `vis` is injected at runtime
require("vis")
---@type any
_G.vis = _G.vis

local plug = require("plugins/vis-plug")
local diredit = plug.plugins.diredit or {}
vis.events.subscribe(vis.events.INIT, function()
    vis:map(
        vis.modes.NORMAL,
        " fm",
        diredit.open_parent,
        "Open file tree in cwd of current file."
    )
    vis:map(vis.modes.NORMAL, " fM", function()
        local handle = io.popen("pwd")
        local cwd = handle and handle:read("*l") or os.getenv("PWD")
        if handle ~= nil then handle:close() end
        if cwd then diredit.open(cwd) end
    end, "Open file tree in cwd.")
end)
