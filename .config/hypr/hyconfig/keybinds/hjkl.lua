local ret = {}

for key, direction in pairs({
    H = "left",
    J = "down",
    K = "up",
    L = "right",
}) do
    table.insert(ret, {
        { Modkeys.super, key },
        hl.dsp.focus({ direction = direction }),
    })

    table.insert(ret, {
        { Modkeys.super, Modkeys.shift, key },
        hl.dsp.window.move({ direction = direction }),
    })
end

return ret
