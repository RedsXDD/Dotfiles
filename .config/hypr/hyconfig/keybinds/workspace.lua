local ret = {}

--[[
--  Go to workspace 1-9 with <Mod + { 1, 2, 3, ..., 9 }>
--  Also move window to workspace 1-9 with <Mod + Shift + { 1, 2, 3, ..., 9 }>
--]]
for nth_workspace = 1, 10 do
    local key = "" .. nth_workspace % 10 -- 10 maps to key 0.
    if key == "0" then goto continue end -- MODKEY + Shift + 0 used for brightnessmng.

    table.insert(ret, 1, {
        { Modkeys.super, key },
        hl.dsp.focus({ workspace = key }),
    })

    table.insert(ret, 1, {
        { Modkeys.super, Modkeys.shift, key },
        hl.dsp.window.move({ workspace = nth_workspace }),
    })

    ::continue::
end

return ret
