local function map(key, action, description)
    return {
        "" .. key,
        action,
        opts = { description = description },
    }
end

local submaps = {
    map("g", hl.dsp.group.toggle(), "Toggle window group"),
    map(
        "h",
        hl.dsp.window.move({ into_group = "l" }),
        "Move window into a group on the left"
    ),
    map(
        "j",
        hl.dsp.window.move({ into_group = "d" }),
        "Move window into a group on the bottom"
    ),
    map(
        "k",
        hl.dsp.window.move({ into_group = "u" }),
        "Move window into a group on the top"
    ),
    map(
        "l",
        hl.dsp.window.move({ into_group = "r" }),
        "Move window into a group on the right"
    ),
    map(
        "e",
        hl.dsp.window.move({ out_of_group = true }),
        "Move window out of group"
    ),
    map("n", hl.dsp.group.next(), "Next window in group"),
    map("p", hl.dsp.group.prev(), "Previous window in group"),
    map(
        "f",
        hl.dsp.group.move_window(),
        "Move window forward in the group order"
    ),
    map(
        "b",
        hl.dsp.group.move_window({ forward = false }),
        "Move window backward in the group order"
    ),
    map("t", hl.dsp.group.lock(), "Toggle group lock"),
}

for i = 1, 10 do
    table.insert(
        submaps,
        map(
            tostring(i % 10),
            hl.dsp.group.active({ index = i }),
            "Focus window " .. i .. " in a group"
        )
    )
end

return {
    ["group management"] = {
        { Modkeys.super, "G" },
        submaps = submaps,
    },
}
