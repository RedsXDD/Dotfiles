-- HACK: Inform LuaLS that `vis` is injected at runtime
require("vis")
---@type any
_G.vis = _G.vis

local plug = require("plugins/vis-plug")
local ts = plug.plugins.treesitter
ts.max_size = 512 * 1024 -- fall back to lpeg on bigger files

vis.events.subscribe(vis.events.INIT, function()
    local cache_home = os.getenv("XDG_CACHE_HOME")
        or os.getenv("HOME") .. "/.cache"
    local ts_highlight_dir = cache_home .. "/vis-plug/plugins/vis-ts-highlight"
    local file = io.popen(ts_highlight_dir .. "/ts.so", "r")
    if not file then
        vis:command("!make -C " .. ts_highlight_dir)
        local file_post = io.popen(ts_highlight_dir .. "/ts.so", "r")
        if not file_post then
            vis:info("Failed to build ts.so file.")
            return
        end
        file_post:close()
    end
    if file ~= nil then file:close() end
end)
