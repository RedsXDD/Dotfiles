hl.layer_rule({
    name = "SwayNC Control Center",
    blur = false,
    blur_popups = false,
    xray = false,
    dim_around = false,
    animation = "slide top",
    match = { namespace = "swaync-control-center" },
})

hl.layer_rule({
    name = "SwayNC Notifications",
    blur = false,
    blur_popups = false,
    xray = false,
    dim_around = false,
    animation = "slide right",
    match = { namespace = "swaync-notification-window" },
})

hl.layer_rule({
    name = "Rofi Menu",
    blur = false,
    blur_popups = false,
    xray = false,
    dim_around = true,
    animation = "popin",
    match = { namespace = "rofi" },
})
