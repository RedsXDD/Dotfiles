local M = {}

---@param icon string
---@param key string
---@param desc string
---@param action function|string
---@return snacks.dashboard.Item
function M.new_section(icon, key, desc, action)
    return { icon = icon, key = key, desc = desc, action = action }
end

---@param choosen_dashboard string
function M.get(choosen_dashboard)
    choosen_dashboard = choosen_dashboard or "dos_rebel"

    local _I, _Section = I, Section -- Borrowing global variables (setfenv doesn't work with require)
    I = require("config.utils").icons
    Section = M.new_section

    local ok, dashboard =
        pcall(require, "config.dashboard." .. tostring(choosen_dashboard))

    if not ok then
        -- HACK: Use "dos_rebel" as a safe fallback (mustn't be deleted!).
        choosen_dashboard = "dos_rebel"
        dashboard = require("config.dashboard.dos_rebel")
    end

    local header = require("config.dashboard.headers"):get(choosen_dashboard)
    local ret = dashboard.get(header)
    I, Section = _I, _Section -- Returning global variables

    return ret
end

return M
