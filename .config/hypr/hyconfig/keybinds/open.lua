local Notify = require("hyconfig.utils.notify")

local misc_workspace = 2
local browser_workspace = 3
local rmpc_workspace = 5

local librewolf_cmd = "librewolf file:///"
    .. os.getenv("HOME")
    .. "/Projects/Bento/index.html"

---@return string
local function rmpccmd()
    local cmd = {
        terminal ~= "wezterm" and terminal
            or "wezterm start --always-new-process --no-auto-connect --domain local",
        "--class rmpc",
        "--",
        "sh -l -c 'rmpc'",
    }
    return table.concat(cmd, " ")
end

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
            { "M", gotowk_and_exec("RMPC", rmpc_workspace, rmpccmd()) },
        },
    },
}
