local U = require("utils.color")
local C = require("utils.palette").get()
local set = require("utils.style").set_style
local plug = require("plugins/vis-plug")
local guides = plug.plugins.guides
guides.char = U.is_tty and "|" or "│"
guides.style = set({ fore = C.comment, italics = true, bold = true })
guides.opacity = 0.35
guides.scan = 100
