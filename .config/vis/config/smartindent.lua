local plug = require("plugins/vis-plug")
local smartindent = plug.plugins.smartindent
smartindent.opens.fish =
    { "^%s*if%s", "^%s*for%s", "^%s*function%s", "^%s*while%s" }
smartindent.closes.fish = { "^end$", "^else$" }
