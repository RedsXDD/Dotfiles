-- HACK: Inform LuaLS that `vis` is injected at runtime
require("vis")
---@type any
_G.vis = _G.vis

vis.events.subscribe(vis.events.INIT, function()
    vis.ui.layout = vis.ui.layouts.HORIZONTAL
    vis:command("set theme neopywal")
    vis:command("set ignorecase true")
    vis:command("set shell /bin/sh")
end)

vis:command_register("sh", function()
    vis:command("!" .. vis.options.shell)
    return true
end, "Spawn shell")

vis:command_register("wa", function()
    for _ in vis:files() do
        vis:command("w!")
    end
    return true
end, "Save all files")

vis:command_register("wqa", function()
    vis:command("wa")
    vis:command("qa!")
    return true
end, "Save all files with and quit afterwards")

vis:command_register("lua", function(arg)
    local has_inspect, inspect = pcall(require, "utils/inspect")
    if has_inspect then
        _G.inspect = function(elem)
            if not elem then return end
            vis:message(inspect.inspect(elem))
        end
    end

    local fn, err = load(table.concat(arg))
    if not fn then
        vis:message("Could not evaluate string: " .. err)
        return
    end
    fn()
    _G.inspect = nil
end, "Evaluate a piece of Lua code")

vis.events.subscribe(vis.events.WIN_OPEN, function()
    vis:command("set tabwidth 4")
    vis:command("set showeof false")
    vis:command("set cursorline true")
    vis:command("set colorcolumn 80")
    vis:command("set numbers true")
    vis:command("set relativenumbers true")
    vis:command("set autoindent true")
    vis:command("set escdelay 1")
    vis:command("set showspaces false")
    vis:command("set showtabs false")
    vis:command("set expandtab on")

    local movement_keys = { "h", "j", "k", "l" }
    for _, key in pairs(movement_keys) do
        vis:unmap(vis.modes.NORMAL, key)
        vis:map(vis.modes.NORMAL, key, "g" .. key)
    end

    vis:map(vis.modes.NORMAL, " y", '"+y"')
    vis:map(vis.modes.NORMAL, " p", '"+p"')
    vis:map(vis.modes.NORMAL, " -", ":vsplit ")
    vis:map(vis.modes.NORMAL, " _", ":split ")
    vis:map(vis.modes.NORMAL, " n", function()
        local fpath = vis.win.file.path
        local handle = io.popen("pwd")
        local cwd = handle and handle:read("*l") or os.getenv("PWD")

        if handle then handle:close() end
        if fpath then
            fpath = fpath:match("(.*/)")
        elseif cwd then
            fpath = cwd
        else
            fpath = "."
        end

        assert(type(fpath) == "string")
        fpath = fpath:gsub("/$", "")
        vis:feedkeys(":e " .. fpath .. "/")
    end)
end)

require("config/plug")
