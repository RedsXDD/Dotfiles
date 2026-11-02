local Notify = require("hyconfig.utils.notify")
local terminal = os.getenv("TERMINAL") or "wezterm"

return {
    { { Modkeys.super, "mouse:272" }, hl.dsp.window.drag() },
    { { Modkeys.super, Modkeys.shift, "mouse:272" }, hl.dsp.window.resize() },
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
