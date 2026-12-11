require("vis")
local plug = require("plugins/vis-plug")
local lspc = plug.plugins.lspc
lspc.ls_map.lua = {
    name = "lua-language-server",
    cmd = "lua-language-server",
    settings = {
        Lua = {
            diagnostics = { globals = { "vis" } },
            telemetry = { enable = false },
        },
    },
    formatting_options = { tabSize = 2, insertSpaces = true },
}

vis.events.subscribe(vis.events.INIT, function()
    vis:unmap(vis.modes.NORMAL, " D")
    vis:map(
        vis.modes.NORMAL,
        "gy",
        function() vis:command("lspc-typeDefinition") end,
        "lspc: jump to t[y]pe definition"
    )

    vis:unmap(vis.modes.NORMAL, "<M-C-k>")
    vis:map(
        vis.modes.NORMAL,
        "gK",
        function() vis:command("lspc-signature-help") end,
        "lspc: signature help"
    )

    -- Inspired by LazyVim.
    vis:unmap(vis.modes.NORMAL, " n")
    vis:map(
        vis.modes.NORMAL,
        "]d",
        function() vis:command("lspc-next-diagnostic") end,
        "lspc: jump to the next available diagnostic"
    )

    vis:unmap(vis.modes.NORMAL, " N")
    vis:map(
        vis.modes.NORMAL,
        "[d",
        function() vis:command("lspc-prev-diagnostic") end,
        "lspc: jump to the previous available diagnostic"
    )
end)
