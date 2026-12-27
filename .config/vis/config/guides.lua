local is_tty = os.getenv("DISPLAY") == nil
local plug = require("plugins/vis-plug")
local guides = plug.plugins.guides
guides.char = is_tty and "|" or "│"
guides.opacity = 0.35
guides.scan = 100
