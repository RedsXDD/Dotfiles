---@class Hyconfig.winrules
local M = {
    terminals = {
        "[Aa]lacritty",
        "[Kk]itty",
        "[Zz]ellij",
        "dev.[Zz]ellij.[Zz]ellij",
        "org.wezfurlong.[Ww]ezterm",
    },
    opacity = {
        level = 1,
        windows = {
            "[Nn]eovide",
            "[Pp]cmanfm",
            "[Pp]cmanfm-qt",
        },
    },
    workspaces = {
        ["1"] = {
            "[Zz]ellij",
            "dev.[Zz]ellij.[Zz]ellij",
        },
        ["2"] = {
            "org.keepassxc.KeePassXC",
            "[Ii]nlyne.*",
            "[Pp]cmanfm",
            "[Pp]cmanfm-qt",
            "[Ll]mms",
        },
        ["3"] = {
            "[Bb]rave-browser",
            "[Ll]ibrewolf",
        },
        ["4"] = {
            "[Gg]imp-[0-9].[0-9][0-9]",
        },
        ["5"] = {
            "rmpc",
        },
        ["6"] = {
            "virt-manager",
        },
    },
}

---@return string
---@param tbl string[]
function M.tbl_to_winclass(tbl)
    assert(type(tbl) == "table", "Expected table, got " .. type(tbl))
    return string.format("^(%s)$", table.concat(tbl, "|"))
end

for _, v in ipairs(M.terminals) do
    table.insert(M.opacity.windows, v)
end

hl.window_rule({
    fullscreen = true,
    match = { class = "^([Zz]ellij|dev.[Zz]ellij.[Zz]ellij)$" },
})

hl.window_rule({
    opacity = M.opacity.level,
    match = {
        class = M.tbl_to_winclass(M.opacity.windows),
    },
})

for workspace_num, class in pairs(M.workspaces) do
    hl.window_rule({
        workspace = "" .. workspace_num,
        match = { class = M.tbl_to_winclass(class) },
    })
end

hl.window_rule({
    name = "Configure Picture-in-Picture windows",
    center = true,
    dim_around = false,
    float = true,
    no_blur = true,
    no_dim = true,
    no_initial_focus = true,
    pin = true,
    size = { 500, 500 },
    match = { initial_title = "^([Pp]icture-in-[Pp]icture)$" },
})

hl.window_rule({
    name = "Configure LMMS ZynAddSubFX windows",
    float = true,
    no_blur = true,
    no_dim = true,
    no_initial_focus = false,
    match = { class = "^([Zz]ynaddsubfx)$" },
})

hl.window_rule({
    name = "Configure LMMS ZynAddSubFX popups",
    float = true,
    no_blur = true,
    no_dim = true,
    no_initial_focus = true,
    -- size = { 100, 50 },
    match = { class = "^()$" },
})

return M
