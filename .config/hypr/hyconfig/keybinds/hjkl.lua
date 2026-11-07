local M = {}
local Keybind = require("hyconfig.utils.keybind")
local layout_bind = Keybind.layout_bind

local LUT = {
    H = { "left", false },
    J = { "down", false },
    K = { "up", true },
    L = { "right", true },
}

for key, direction in pairs(LUT) do
    table.insert(M, {
        { Modkeys.super, key },
        layout_bind({
            dwindle = hl.dsp.focus({ direction = direction[1] }),
            master = hl.dsp.focus({ direction = direction[1] }),
            scrolling = hl.dsp.focus({ direction = direction[1] }),
            monocle = function()
                local window = hl.get_active_window()
                if not window then return end
                hl.dispatch(hl.dsp.window.cycle_next({
                    next = direction[2],
                    floating = window.floating,
                    tiled = not window.floating,
                }))
            end,
        }),
    })

    table.insert(M, {
        { Modkeys.super, Modkeys.shift, key },
        hl.dsp.window.move({ direction = direction[1] }),
    })
end

return M
