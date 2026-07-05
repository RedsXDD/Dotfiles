local M = {}
M.opacity = 0.9
M.transparent_windows = {
    "[Nn]eovide",
    "[Pp]cmanfm",
    "[Pp]cmanfm-qt",
}

hl.window_rule({
    opacity = M.opacity,
    match = {
        class = string.format(
            "^(%s)$",
            table.concat(M.transparent_windows, "|")
        ),
    },
})

M.workspaces = {
    ["1"] = {
        "[Zz]ellij",
    },
    ["2"] = {
        "org.keepassxc.KeePassXC",
        "[Ii]nlyne.*",
        "[Pp]cmanfm",
        "[Pp]cmanfm-qt",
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
}

for workspace_num, class in pairs(M.workspaces) do
    hl.window_rule({
        workspace = "" .. workspace_num,
        match = { class = string.format("^(%s)$", table.concat(class, "|")) },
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
