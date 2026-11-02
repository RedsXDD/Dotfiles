local Notify = require("hyconfig.utils.notify")

--[[ Display notifications with <Mod + N> + key. ]]
return {
    notify = {
        { Modkeys.super, "N" },
        submaps = {
            { "M", "swaync-client --toggle-panel" },
            { "C", "swaync-client --close-all" },
            { "B", "batterymng peek" },
            {
                "W",
                function()
                    Notify.send({
                        icon = "custom_tmux",
                        title = "Current Workspace",
                        msg = string.format(
                            "Current workspace: %s",
                            hl.get_active_workspace().name
                        ),
                    })
                    hl.dispatch(hl.dsp.submap("reset"))
                end,
            },
            {
                "D",
                function()
                    local date = tostring(os.date("%A, %d %B %Y"))
                    local time = tostring(os.date("%r UTC %Z"))

                    Notify.send({
                        icon = "custom_schedule",
                        title = "Date & Time",
                        msg = string.format("%s\nAt %s", date, time),
                    })
                    hl.dispatch(hl.dsp.submap("reset"))
                end,
            },
        },
    },
}
