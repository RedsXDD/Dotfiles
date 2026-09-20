local Notify = require("hyconfig.utils.notify")
local terminal = os.getenv("TERMINAL") or "wezterm"

local misc_workspace = 2
local browser_workspace = 3
local rmpc_workspace = 5

local rmpc_cmd = (function()
    if terminal == "wezterm" then
        return terminal .. " start --always-new-process --no-auto-connect"
    else
        return terminal
    end
end)() .. " --class 'rmpc' -e sh -l -c 'rmpc'"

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

--[[ Open certain applications with <Mod + O> + key. ]]
return {
    open = {
        { Modkeys.super, "O" },
        submaps = {
            { "B", gotowk_and_exec("Brave", browser_workspace, "brave") },
            { "E", gotowk_and_exec("Pcmanfm", misc_workspace, "pcmanfm") },
            {
                "L",
                gotowk_and_exec("Librewolf", browser_workspace, librewolf_cmd),
            },
            {
                "K",
                gotowk_and_exec("Keepassxc", misc_workspace, "keepassxc"),
            },
            { "M", gotowk_and_exec("RMPC", rmpc_workspace, rmpc_cmd) },
        },
    },
}
