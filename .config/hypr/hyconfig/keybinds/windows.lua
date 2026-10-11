---@param pin? boolean
local function toggle_floating(pin)
    hl.dispatch(hl.dsp.window.float())
    hl.dispatch(hl.dsp.window.center())

    local is_floating = hl.get_active_window().floating
    if not is_floating then return end
    hl.dispatch(hl.dsp.window.resize({ x = 1500, y = 1000 }))

    if pin then hl.dispatch(hl.dsp.window.pin()) end
end

local function toggle_pin() toggle_floating(true) end

return {
    { { Modkeys.super, "Space" }, hl.dsp.layout("swapwithmaster") },
    { { Modkeys.alt, "F4" }, hl.dsp.window.close() },
    {
        { Modkeys.alt, "F11" },
        hl.dsp.window.fullscreen({ mode = "fullscreen" }),
    },
    { { Modkeys.super, "P" }, toggle_pin },
    { { Modkeys.super, "Z" }, toggle_floating },
    {
        { Modkeys.super, "M" },
        hl.dsp.window.fullscreen({ mode = "maximized" }),
    },
    {
        { Modkeys.super, "X" },
        hl.dsp.exec_cmd("hypr_minimize"),
    },
}
