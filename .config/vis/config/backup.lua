local function mb(n) return n * 1024 * 1024 end
local plug = require("plugins/vis-plug")
local backup = plug.plugins.backup or {}
local data_home = os.getenv("XDG_DATA_HOME")
    or os.getenv("HOME") .. "/.local/share"

local backup_dir = data_home .. "/vis/backup"
backup.set_directory(backup_dir)
backup.time_format = "%H-%M-%S-"
backup.byte_limit = mb(1)
backup.get_fname = function(dir, path)
    return dir
        .. "/"
        .. os.date(backup.time_format)
        .. string.gsub(path, "/", "%%")
        .. "~"
end
