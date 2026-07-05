local M = {}
local Keybind = require("hyconfig.utils.keybind")
local Notify = require("hyconfig.utils.notify")
local terminal = os.getenv("TERMINAL") or "wezterm"

-- HACK: Having to press `Caps` all the time is just dumb.
local mod = {
    modkey = "SUPER",
    shift = "SHIFT",
    ctrl = "CTRL",
    alt = "ALT",
}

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

M.keybinds = {
    -- stylua: ignore start
    -- FIX: not for `master` layout.
    -- { { modkey, "mouse:272" }, hl.dsp.layout("promote"), opts = { mouse = true, release = true } },
    { { mod.modkey, "mouse:272" }, hl.dsp.window.drag(), opts = { mouse = true } },
    { { mod.modkey, "mouse:272" }, hl.dsp.window.float(), opts = { mouse = true, click = true } },
    { { mod.modkey, mod.shift, "mouse:272" }, hl.dsp.window.resize(), opts = { mouse = true } },
    -- stylua: ignore end
    { { mod.alt, "F4" }, hl.dsp.window.close() },
    { { mod.alt, "F11" }, hl.dsp.window.fullscreen({ mode = "fullscreen" }) },
    { { mod.modkey, "Space" }, hl.dsp.layout("swapwithmaster") },
    { { mod.modkey, "P" }, toggle_pin },
    { { mod.modkey, "Z" }, toggle_floating },
    { { mod.modkey, "M" }, hl.dsp.window.fullscreen({ mode = "maximized" }) },
    {
        { mod.modkey, mod.shift, "R" },
        function()
            Notify.send({ msg = "Sucessfully reloaded config." })
            hl.dispatch(hl.dsp.exec_cmd("hyprctl reload; hyprpm reload"))
        end,
    },
    { { mod.modkey, "Return" }, terminal },
    {
        { mod.modkey, mod.shift, "Return" },
        "alacritty --class 'zellij' -e sh -l -c 'tv --hide-status-bar --no-remote --ansi zellij'",
    },
    { { mod.alt, "Tab" }, "rofi_launch window" },
    { { mod.modkey, "D" }, "rofi_launch drun" },
    { { mod.modkey, "F" }, "rofi_launch filebrowser" },
    { { mod.modkey, mod.shift, "D" }, "rofi_launch run" },
    { { mod.modkey, "C" }, "rofi_calc" },
    { { mod.modkey, "Print" }, "rofi_grimblast" },
    { { mod.modkey, "F1" }, "rofi_bookmarks" },
    { { mod.modkey, "F2" }, "rofi_archwiki" },
    { { mod.modkey, "F3" }, "rofi_wallpaper" },
    { { mod.modkey, "F4" }, "rofi_wallhaven" },
    { { mod.modkey, "F5" }, "rofi_mpd" },
    { { mod.modkey, "F9" }, "rofi_emojis" },
    { { mod.modkey, "F10" }, "rofi_nerdfont" },
    { { mod.modkey, "F11" }, "rofi_kaomojis" },
    { { mod.modkey, "F12" }, "powermenu" },
    {
        { mod.modkey, mod.shift, "Equal" },
        "brightnessmng up",
        opts = { repeating = true },
    },
    {
        { mod.modkey, mod.shift, "Minus" },
        "brightnessmng down",
        opts = { repeating = true },
    },
    {
        { mod.modkey, mod.shift, "0" },
        "brightnessmng toggle",
        opts = { repeating = true },
    },
    { { mod.modkey, "0" }, "volmng mute", opts = { repeating = true } },
    { { mod.modkey, "Equal" }, "volmng up", opts = { repeating = true } },
    { { mod.modkey, "Minus" }, "volmng down", opts = { repeating = true } },
    {
        { mod.modkey, mod.alt, "0" },
        "rmpcmng volume mute",
        opts = { repeating = true },
    },
    {
        { mod.modkey, mod.alt, "Equal" },
        "rmpcmng volume up",
        opts = { repeating = true },
    },
    {
        { mod.modkey, mod.alt, "Minus" },
        "rmpcmng volume down",
        opts = { repeating = true },
    },
    { "XF86MonBrightnessUp", "brightnessmng up", opts = { repeating = true } },
    {
        "XF86MonBrightnessDown",
        "brightnessmng down",
        opts = { repeating = true },
    },
    { "XF86AudioRaiseVolume", "volmng up", opts = { repeating = true } },
    { "XF86AudioLowerVolume", "volmng down", opts = { repeating = true } },
    -- stylua: ignore end
}

for key, direction in pairs({
    H = "left",
    J = "down",
    K = "up",
    L = "right",
}) do
    table.insert(
        M.keybinds,
        { { mod.modkey, key }, hl.dsp.focus({ direction = direction }) }
    )
    table.insert(M.keybinds, {
        { mod.modkey, mod.shift, key },
        hl.dsp.window.move({ direction = direction }),
    })
end

--[[ Resize active window by using <Mod + R> + { h, j, k, l }. ]]
M.keybinds.resize = {
    { mod.modkey, "R" },
    submaps = (function()
        ---@class Hyconfig.keybinds.resize_submaps.ret
        ---@field [1] string
        ---@field [2] fun()
        ---@field opts HL.BindOptions

        ---@return Hyconfig.keybinds.resize_submaps.ret
        ---@param key string
        ---@param x_step number
        ---@param y_step number
        local function setmap(key, x_step, y_step)
            ---@type Hyconfig.keybinds.resize_submaps.ret
            return {
                "" .. key,
                function()
                    hl.dispatch(hl.dsp.window.resize({
                        x = x_step,
                        y = y_step,
                        relative = true,
                    }))
                end,
                opts = { repeating = true },
            }
        end

        local resize_step = 50
        return {
            setmap("H", -resize_step, 0),
            setmap("J", 0, resize_step),
            setmap("K", 0, -resize_step),
            setmap("L", resize_step, 0),
        }
    end)(),
}

M.keybinds.gaps = {
    { mod.modkey, "G" },
    submaps = (function()
        ---@return Hyconfig.keybinds.resize_submaps.ret
        ---@param key string
        ---@param gaps_opt string
        ---@param increment_step number
        ---@diagnostic disable-next-line: unused-local, unused-function
        local function setmap(key, gaps_opt, increment_step)
            assert(
                gaps_opt == "gaps_in" or gaps_opt == "gaps_out",
                "Invalid gaps configuration option for setmap."
            )

            ---@type Hyconfig.keybinds.resize_submaps.ret
            return {
                "" .. key,
                opts = { repeating = true },
                function()
                    local gaps =
                        hl.get_config(string.format("general.%s", gaps_opt))

                    for direction, current_value in pairs(gaps) do
                        gaps[direction] = current_value + increment_step
                    end

                    hl.config({
                        general = {
                            ["" .. gaps_opt] = gaps,
                        },
                    })
                end,
            }
        end

        return {
            setmap("H", "gaps_in", 5),
            setmap("J", "gaps_out", 5),
            setmap("K", "gaps_out", -5),
            setmap("L", "gaps_in", -5),
        }
    end)(),
}

--[[ Display notifications with <Mod + N> + key. ]]
M.keybinds.notify = {
    { mod.modkey, "N" },
    submaps = {
        { "P", "swaync-client --toggle-panel" },
        { "C", "swaync-client --close-all" },
        { "B", "batterymng peek" },
        {
            "W",
            function()
                Notify.send({
                    icon = "custom_tmux",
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
                    title = "Date & Time",
                    msg = string.format("%s\nAt %s", date, time),
                })
                hl.dispatch(hl.dsp.submap("reset"))
            end,
        },
    },
}

--[[ Open certain applications with <Mod + O> + key. ]]
M.keybinds.open = {
    { mod.modkey, "O" },
    submaps = (function()
        local misc_workspace = 2
        local browser_workspace = 3
        local rmpc_workspace = 5

        local rmpc_cmd = terminal .. " -e --class 'rmpc' -- sh -l -c 'rmpc'"
        local librewolf_cmd = "librewolf file:///"
            .. os.getenv("HOME")
            .. "/Projects/Bento/index.html"

        ---@param prog string
        ---@param workspace number
        ---@param cmd string
        ---@return function
        local function gotowk_and_exec(prog, workspace, cmd)
            return function()
                Notify.send({ msg = "Opening " .. prog })
                hl.dispatch(hl.dsp.submap("reset"))
                hl.dispatch(hl.dsp.focus({ workspace = workspace }))
                hl.dispatch(hl.dsp.exec_cmd(cmd))
            end
        end

        return {
            { "B", gotowk_and_exec("Brave", browser_workspace, "brave") },
            { "E", gotowk_and_exec("Pcmanfm", misc_workspace, "pcmanfm") },
            { "K", gotowk_and_exec("Keepassxc", misc_workspace, "keepassxc") },
            {
                "L",
                gotowk_and_exec("Librewolf", browser_workspace, librewolf_cmd),
            },
            { "M", gotowk_and_exec("RMPC", rmpc_workspace, rmpc_cmd) },
        }
    end)(),
}

--[[
--  Go to workspace 1-9 with <Mod + { 1, 2, 3, ..., 9 }>
--  Also move window to workspace 1-9 with <Mod + Shift + { 1, 2, 3, ..., 9 }>
--]]
for nth_workspace = 1, 10 do
    local key = "" .. nth_workspace % 10 -- 10 maps to key 0.
    if key == "0" then goto continue end -- MODKEY + Shift + 0 used for brightnessmng.

    table.insert(M.keybinds, 1, {
        { mod.modkey, key },
        hl.dsp.focus({ workspace = key }),
    })

    table.insert(M.keybinds, 1, {
        { mod.modkey, mod.shift, key },
        hl.dsp.window.move({ workspace = nth_workspace }),
    })

    ::continue::
end

-- PERF: Main for loop that sets all keybinds from M.keybinds table.
for name, keybind in pairs(M.keybinds) do
    local bind = Keybind.format_keybind(keybind[1])

    --[[
    --  HACK:
    --  Submappings are defined as:
    --  M.keybinds = {
    --      somesubmap = { ... }, <- type() detects these as "string".
    --  }
    --  While regular keybinds are defined with:
    --  M.keybinds = {
    --      { { keys ... }, dispatch ..., opts = { ...} },
    --      { { keys ... }, dispatch ..., opts = { ...} },
    --      { { keys ... }, dispatch ..., opts = { ...} },
    --  }
    --  So we can filter out which are and which aren't submappings by
    --  using the type(...) == "string" test.
    --]]
    if type(name) == "string" then
        Keybind.set_submap({
            name = name,
            activation_bind = bind,
            submaps = keybind.submaps,
        })
    else
        Keybind.set_keymap({
            bind = bind,
            dispatch = keybind[2] --[[@as HL.Dispatcher]],
            opts = keybind.opts or {},
        })
    end
end
