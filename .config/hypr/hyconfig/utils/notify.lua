---@diagnostic disable: unused-local, unused-function
local M = {}
local vim = require("hyconfig.utils.vim")

---@class Hyconfig.utils.notify.config
local default_config = {
    app_name = "Hyprland",
    icon = "custom_hyprland",
    font_size = 25,
    timeout = 8000,
    use_hlnotify = false,
    urgency = "info",
}
default_config.title = default_config.app_name

---@param urgency Hyconfig.utils.notify.notify_send_urgencies|Hyconfig.hyprctl_urgencies
---@return Hyconfig.hyprctl_urgencies
local function normalize_hl_urgencies(urgency)
    local LUT = {
        low = "ok",
        normal = "info",
        critical = "error",
    }

    urgency = string.lower(urgency or "info")
    return LUT[urgency] or urgency
end

---@param urgency Hyconfig.utils.notify.notify_send_urgencies|Hyconfig.hyprctl_urgencies
---@return Hyconfig.utils.notify.notify_send_urgencies
local function normalize_notifysend_urgencies(urgency)
    local LUT = {
        ok = "low",
        low = "low",
        confused = "normal",
        hint = "normal",
        info = "normal",
        normal = "normal",
        warning = "critical",
        critical = "critical",
        error = "critical",
    }

    urgency = string.lower(urgency or "normal")
    return LUT[urgency] or "normal"
end

---@param str string
---@param option? string|number
local function strconcat_on_opt(str, option)
    if not option then return "" end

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

    return str .. option
end

---@param config? Hyconfig.utils.notify.config
---@return HL.Dispatcher
function M.send(config)
    -- HACK: we return no_op() so that this function can be
    -- successfully passed into hl.dispatch() directly without problems.
    local ret = hl.dsp.no_op()

    local options = vim.tbl_deep_extend("force", default_config, config or {})
    if not options.msg then return ret end
    assert(
        options.title and options.app_name,
        "Expected to have notification title and app name defined."
    )

    local cmd = {
        "notify-send",
        strconcat_on_opt("--app-name=", options.app_name),
        strconcat_on_opt("--expire-time=", options.timeout),
        strconcat_on_opt("--icon=", options.icon),
        strconcat_on_opt("--hint=", options.hint),
        strconcat_on_opt("--replace-id=", options.replace_id),
        strconcat_on_opt(
            "--urgency=",
            normalize_notifysend_urgencies(options.urgency)
        ),
        "'" .. options.title .. "'",
        "'" .. options.msg .. "'",
    }

    local ok = pcall(hl.dispatch, hl.dsp.exec_cmd(table.concat(cmd, " ")))
    if not ok or options.use_hlnotify then
        hl.notification.create({
            text = options.msg,
            timeout = options.timeout,
            icon = normalize_hl_urgencies(options.urgency),
        })
    end

    return ret
end

return M
