local plug = require("plugins/vis-plug")
local gitsigns = plug.plugins.gitsigns

---@type "number" | "bar" | "background" gitsigns.display = "background"
gitsigns.display = "number"
gitsigns.opacity = 0.2
gitsigns.blame = true
