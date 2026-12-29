local plug = require("plugins/vis-plug")
local surround = plug.plugins.surround
local prefix = "go"

---@param key string
local function setkey(key) return prefix .. tostring(key) end
surround.prefix = {
    add = { setkey("a"), setkey("a") },
    change = { setkey("r"), setkey("r") },
    delete = { setkey("d"), setkey("d") },
}
