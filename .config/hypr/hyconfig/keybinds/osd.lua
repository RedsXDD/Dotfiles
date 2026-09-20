return {
    {
        "XF86MonBrightnessDown",
        "brightnessmng down",
        opts = { repeating = true },
    },
    { "XF86MonBrightnessUp", "brightnessmng up", opts = { repeating = true } },
    { "XF86AudioRaiseVolume", "volmng up", opts = { repeating = true } },
    { "XF86AudioLowerVolume", "volmng down", opts = { repeating = true } },
    {
        { Modkeys.super, Modkeys.shift, "Minus" },
        "brightnessmng down",
        opts = { repeating = true },
    },
    {
        { Modkeys.super, Modkeys.shift, "Equal" },
        "brightnessmng up",
        opts = { repeating = true },
    },
    {
        { Modkeys.super, Modkeys.shift, "0" },
        "brightnessmng toggle",
        opts = { repeating = true },
    },
    { { Modkeys.super, "0" }, "volmng mute", opts = { repeating = true } },
    { { Modkeys.super, "Equal" }, "volmng up", opts = { repeating = true } },
    { { Modkeys.super, "Minus" }, "volmng down", opts = { repeating = true } },
    {
        { Modkeys.super, Modkeys.alt, "0" },
        "rmpcmng volume mute",
        opts = { repeating = true },
    },
    {
        { Modkeys.super, Modkeys.alt, "Equal" },
        "rmpcmng volume up",
        opts = { repeating = true },
    },
    {
        { Modkeys.super, Modkeys.alt, "Minus" },
        "rmpcmng volume down",
        opts = { repeating = true },
    },
}
