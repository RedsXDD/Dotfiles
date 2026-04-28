local M = {}
local has_display = vim.env.DISPLAY ~= nil

---@return table
---@param icons string|table
function M.get(icons)
    if type(icons) == "string" then return require("config.icons." .. icons).get(has_display) end
    if type(icons) ~= "table" then return {} end

    local ret = {}
    for _, icon in ipairs(icons) do
        ret[icon] = require("config.icons." .. icon).get(has_display)
    end
    return ret
end

return M
