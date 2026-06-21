local M = {}

M.curves = {
    shot = { { 0.2, 1.0 }, { 0.2, 1.0 } },
    overshot = { { 0.13, 0.99 }, { 0.29, 1.1 } },
    swipe = { { 0.6, 0.0 }, { 0.2, 1.05 } },
    linear = { { 0.0, 0.0 }, { 1.0, 1.0 } },
    progressive = { { 1.0, 0.0 }, { 0.6, 1.0 } },
}

M.animations = {
    {
        "layersIn",
        speed = 4,
        bezier = "swipe",
    },
    {
        "layersOut",
        speed = 8,
        bezier = "shot",
    },
    {
        "fade",
        speed = 3,
        bezier = "linear",
    },
    {
        "windowsIn",
        speed = 3,
        bezier = "swipe",
        style = "slide",
    },
    {
        "windowsOut",
        speed = 6,
        bezier = "linear",
        style = "popin",
    },
    {
        "workspaces",
        speed = 6,
        bezier = "shot",
        style = "slidevert",
    },
    {
        "specialWorkspace",
        speed = 3,
        bezier = "swipe",
        style = "slidefade",
    },
    {
        "border",
        speed = 4,
        bezier = "linear",
    },
    {
        "borderangle",
        speed = 100,
        bezier = "linear",
        style = "loop",
    },
}

for curve, points in pairs(M.curves) do
    hl.curve(curve, { type = "bezier", points = points })
end

for _, animation in ipairs(M.animations) do
    animation.leaf = animation[1]
    animation.enabled = true
    table.remove(animation, 1)
    hl.animation(animation)
end
