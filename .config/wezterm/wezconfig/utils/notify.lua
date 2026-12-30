local cmd = {}
local wezterm = require("wezterm")
local vim = require("wezconfig.utils.vim")

---@class Wezconfig.utils.notify.config
local default_config = {
    app_name = "Wezterm",
    icon = "org.wezfurlong.wezterm",
    timeout = 8000,
    urgency = "normal",
}

---@param t table
---@param v any
local function has_value(t, v)
    for _, value in ipairs(t) do -- luacheck: ignore 213
        if value == v then return true end
    end
    return false
end

---@param str string
---@param option? string|number
local function cmd_concat(str, option)
    if not option then return end

    assert(
        type(str) == "string",
        string.format([[Expected type(str) == "string", got "%s"]], type(str))
    )

    assert(
        type(option) == "string" or type(option) == "number",
        string.format(
            [[Expected type(option) == "string|number", got "%s"]],
            type(option)
        )
    )

    cmd[#cmd + 1] = str .. option
end

---@param config? Wezconfig.utils.notify.config
local function notify(config)
    local options = vim.tbl_deep_extend("force", default_config, config or {})
    if not options.msg then return end
    assert(options.app_name, "Expected to have notification app name defined.")

    options.title = options.title or options.app_name
    if not has_value({ "low", "normal", "critical" }, options.urgency) then
        options.urgency = "normal"
    end

    cmd = {
        "notify-send",
        "--urgency=" .. options.urgency,
        options.title,
        options.msg,
    }

    cmd_concat("--app-name=", options.app_name)
    cmd_concat("--hint=", options.hint)
    cmd_concat("--icon=", options.icon)
    cmd_concat("--replace-id=", options.replace_id)
    cmd_concat("--expire-time=", options.timeout)

    wezterm.run_child_process(cmd)
end

return notify
