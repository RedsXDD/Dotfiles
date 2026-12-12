local Notify = require("hyconfig.utils.notify")
local terminal = os.getenv("TERMINAL")

local max_zoom = 3
local min_zoom = 1
local zoom_toggle_factor = 1.5

---@param offset number
---@return nil
local function zoom(offset)
    local current = hl.get_config("cursor.zoom_factor")
    if offset ~= nil then
        current = current + offset
    elseif current ~= min_zoom then
        current = min_zoom
    else
        current = zoom_toggle_factor
    end
    current = math.max(min_zoom, math.min(max_zoom, current))
    hl.config({ cursor = { zoom_factor = current } })
end

---@return string
local function zel()
    local tv = "tv --hide-status-bar --no-remote --ansi zellij"
    local cmd = {
        terminal ~= "wezterm" and terminal
            or "wezterm start --always-new-process --no-auto-connect --domain local",
        "--class zellij",
        "--",
        "sh -l -c",
        string.format("'%s'", tv),
    }

    return table.concat(cmd, " ")
end

return {
    --[[ Click middle mouse button to toggle zoom, scroll up/down while holding SUPER to increase/decrease zoom. ]]
    { { Modkeys.super, "mouse:274" }, zoom },
    { { Modkeys.super, "mouse_up" }, function() zoom(0.5) end },
    { { Modkeys.super, "mouse_down" }, function() zoom(-0.5) end },
    { { Modkeys.super, "mouse:272" }, hl.dsp.window.drag() },
    { { Modkeys.super, Modkeys.shift, "mouse:272" }, hl.dsp.window.resize() },
    { { Modkeys.super, "Return" }, "zellij terminal --create default" },
    { { Modkeys.super, Modkeys.shift, "Return" }, zel() },
    {
        { Modkeys.super, Modkeys.shift, "R" },
        function()
            Notify.send({ msg = "Sucessfully reloaded config." })
            hl.dispatch(hl.dsp.exec_cmd("hyprctl reload; hyprpm reload"))
        end,
    },
}
