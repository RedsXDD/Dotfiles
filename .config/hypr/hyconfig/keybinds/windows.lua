local Keybind = require("hyconfig.utils.keybind")
local layout_bind = Keybind.layout_bind

---@param layout_msg string
local function alter_order(layout_msg)
    return function()
        local window = hl.get_active_window()
        if not window then return end
        hl.dispatch(hl.dsp.layout(layout_msg))
        if window.floating then
            hl.dispatch(hl.dsp.window.alter_zorder({ mode = "top" }))
        end
    end
end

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
    {
        { Modkeys.super, "Tab" },
        function()
            local window = hl.get_active_window()
            if not window then return end
            hl.dispatch(hl.dsp.window.cycle_next({
                floating = not window.floating,
                tiled = window.floating,
            }))
        end,
    },
    {
        { Modkeys.super, "Space" },
        layout_bind({
            dwindle = alter_order("movetoroot"),
            master = alter_order("swapwithmaster"),
            scrolling = alter_order("promote"),
            monocle = alter_order("cyclenext"),
        }),
    },
    { { Modkeys.super, "P" }, toggle_pin },
    { { Modkeys.super, "Z" }, toggle_floating },
    { { Modkeys.alt, "F4" }, hl.dsp.window.close() },
    {
        { Modkeys.alt, "F11" },
        hl.dsp.window.fullscreen({ mode = "fullscreen" }),
    },
    {
        { Modkeys.super, "M" },
        hl.dsp.window.fullscreen({ mode = "maximized" }),
    },
    {
        { Modkeys.super, "X" },
        hl.dsp.exec_cmd("hypr_minimize"),
    },
}
