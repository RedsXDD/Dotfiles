local darkening_percentage = 0.2
local U = require("utils/color")
local C = require("utils/palette").get()
local set = require("utils/style").set_style
local msg = {}
local diagnostics_severities = { "error", "warn", "info", "hint" }
for i, serverity in ipairs(diagnostics_severities) do
    msg[i] = set({
        back = U.blend(C[serverity], C.background, darkening_percentage),
        fore = C[serverity],
        bold = true,
        italics = true,
    })
end

local diagnostics = require("plugins/vis-diagnostics")
diagnostics.draw_letters = true
diagnostics.styles = {
    message = msg,
    letters = U.is_tty and diagnostics.styles.letters or {
        "",
        "",
        "",
        "",
    },
}
