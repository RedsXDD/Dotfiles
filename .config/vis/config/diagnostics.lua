local is_tty = os.getenv("DISPLAY") == nil
local diagnostics = require("plugins/vis-diagnostics")
diagnostics.draw_letters = true
diagnostics.styles = diagnostics.styles or {}
diagnostics.styles.letters = is_tty and diagnostics.styles.letters
    or {
        "",
        "",
        "",
        "",
    }

diagnostics.cap = {
    left = "█",
    right = "█",

    -- left = "",
    -- right = "",

    -- left = "",
    -- right = "",

    -- left = "",
    -- right = "",

    -- left = "",
    -- right = "",

    -- left = "",
    -- right = "",
}
