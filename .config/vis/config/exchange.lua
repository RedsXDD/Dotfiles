local prefix = "go"

---@param key string
local function setkey(key) return prefix .. tostring(key) end
require("plugins/vis-exchange").options = {
    exchange = { setkey("x"), setkey("x") },
    clear = "<C-c>",
    line = setkey("xx"),
}
