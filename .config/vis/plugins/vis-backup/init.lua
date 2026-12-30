local function mb(n) return n * 1024 * 1024 end
local backup = {}
local data_home = os.getenv("XDG_DATA_HOME")
    or os.getenv("HOME") .. "/.local/share"

local backup_dir = data_home .. "/vis/backup"
backup.directory = backup_dir
backup.time_format = "%H-%M-%S-"
backup.byte_limit = mb(1)
backup.get_fname = function(dir, path)
    return dir
        .. "/"
        .. os.date(backup.time_format)
        .. string.gsub(path, "/", "%%")
        .. "~"
end

backup.create_directory = function() os.execute("mkdir -p " .. backup.directory) end
backup.set_directory = function(new_value)
    backup.directory = new_value
    backup.create_directory()
end

return function()
    vis.events.subscribe(vis.events.FILE_SAVE_PRE, function(file, path)
        if file.size > backup.byte_limit then return end

        if path == nil then return end
        local backup_path = backup.get_fname(backup.directory, path)
        local backup_file = io.open(backup_path, "w")
        local current_file = io.open(path)
        if backup_file == nil or current_file == nil then return end

        for line in current_file:lines() do
            backup_file:write(line .. "\n")
        end

        backup_file:close()
    end)
end
