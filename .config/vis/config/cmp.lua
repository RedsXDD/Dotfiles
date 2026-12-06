local U = require("utils.color")
local C = require("utils.palette").get()
local set = require("utils.style").set_style
local plug = require("plugins/vis-plug")
local cmp = plug.plugins.cmp
cmp.docs = true
cmp.styles.menu = set({ back = C.dim_bg })
cmp.styles.match = set({ fore = C.color5, bold = true, italics = true })
cmp.styles.selected = set({
    back = U.blend(C.background, C.foreground, 0.75),
    bold = true,
})
