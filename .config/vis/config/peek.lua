local C = require("utils.palette").get()
local set = require("utils.style").set_style
local plug = require("plugins/vis-plug")
local peek = plug.plugins.peek
peek.docs = 8
peek.styles.popup = set({ back = C.dim_bg })
