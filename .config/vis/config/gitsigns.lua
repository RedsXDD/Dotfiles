local C = require("utils.palette").get()
local set = require("utils.style").set_style
local plug = require("plugins/vis-plug")
local gitsigns = plug.plugins.gitsigns

---@type "number" | "bar" | "background" gitsigns.display = "background"
gitsigns.display = "background"
gitsigns.opacity = 0.2
gitsigns.base = C.background
gitsigns.colors = {
    add = C.color2,
    change = C.color6,
    removed = C.color1,
}
gitsigns.blame = true
gitsigns.blame_style = set({
    fore = C.comment,
    italics = true,
    bold = true,
})
