local C = require("utils.palette").get()
local plug = require("plugins/vis-plug")
local statusbar = plug.plugins.statusbar
statusbar.mode = "style"
statusbar.inactive = "fore:" .. C.comment
