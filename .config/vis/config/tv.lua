-- HACK: Inform LuaLS that `vis` is injected at runtime
require("vis")
---@type any
_G.vis = _G.vis

local config_home = os.getenv("XDG_CONFIG_HOME")
    or os.getenv("HOME") .. "/.config"

require("plugins/vis-tv-open")
require("plugins/vis-tv-mru")
vis.events.subscribe(vis.events.INIT, function()
    vis:map(
        vis.modes.NORMAL,
        " fr",
        function() vis:command("tvmru") end,
        "Open most recent files."
    )

    vis:map(
        vis.modes.NORMAL,
        " fc",
        function() vis:command("tv --search-path " .. config_home .. "/vis") end,
        "Open vis configuration files."
    )

    vis:map(vis.modes.NORMAL, " ff", function()
        local buffers = {}
        local pwd = os.getenv("PWD")

        local function file_of(win)
            return win and win.file and buffers[win.file.path]
        end

        local function parent(path)
            local dir = path:match("^(.*)/[^/]*$")
            return (dir == nil or dir == "") and "/" or dir,
                path:match("[^/]*$")
        end

        local path = vis.win.file.path
        local st = file_of(vis.win)
        if st then
            if st.dir ~= "/" then pwd = parent(st.dir) end
            return
        end

        ---@diagnostic disable-next-line: unnecessary-if
        if path then
            pwd = parent(path)
        else
            pwd = os.getenv("PWD") or "/"
        end

        vis:command("tv --search-path " .. pwd)
    end, "Find files in cwd of current file.")

    vis:map(vis.modes.NORMAL, " fF", function()
        local handle = io.popen("pwd")
        local pwd = handle and handle:read("*l") or os.getenv("PWD")
        if handle ~= nil then handle:close() end
        vis:command(
            "tv" .. (not pwd and "" or " --search-path " .. tostring(pwd))
        )
    end, "Find files in cwd.")
end)
