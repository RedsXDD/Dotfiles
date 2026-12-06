local C = require("utils.palette").get()
require("plugins/vis-exchange").options = {
    exchange = { " ox", " ox" },
    clear = "<C-c>",
    line = " oxx",
    style = string.format("fore:%s,reverse,bold", C.color16),
}
