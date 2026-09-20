local Notify = require("hyconfig.utils.notify")
local terminal = os.getenv("TERMINAL") or "wezterm"

return {
    -- FIX: not for `master` layout.
    -- { { modkey, "mouse:272" }, hl.dsp.layout("promote"), opts = { mouse = true, release = true } },
    {
        { Modkeys.super, "mouse:272" },
        hl.dsp.window.drag(),
        opts = { mouse = true },
    },
    {
        { Modkeys.super, "mouse:272" },
        hl.dsp.window.float(),
        opts = { mouse = true, click = true },
    },
    {
        { Modkeys.super, Modkeys.shift, "mouse:272" },
        hl.dsp.window.resize(),
        opts = { mouse = true },
    },
    {
        { Modkeys.super, Modkeys.shift, "R" },
        function()
            Notify.send({ msg = "Sucessfully reloaded config." })
            hl.dispatch(hl.dsp.exec_cmd("hyprctl reload; hyprpm reload"))
        end,
    },
    -- {
    --     { Modkey.super, Modkey.shift, "Return" },
    --     "alacritty --class 'zellij' -e sh -l -c 'tv --hide-status-bar --no-remote --ansi zellij'",
    -- },
    {
        { Modkeys.super, "Return" },
        (function()
            if terminal == "wezterm" then
                return terminal .. " start --always-new-process"
            else
                return terminal
            end
        end)(),
    },
}
