local plug = require("plugins/vis-plug")
local surround = plug.plugins.surround
surround.prefix = {
    add = { " oa", " oa" },
    change = { " or", " or" },
    delete = { " od", " od" },
}
