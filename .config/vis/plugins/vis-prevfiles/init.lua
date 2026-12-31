-- Load after require('vis') in visrc.lua.
local progname = ...
local M = {
    ignore = {},
    history_limit = math.huge,
}

local alternate_keys = { "<C-6>", "<C-^>" }
local history = {}
local current_path, previous_path
local jumping = false

local function is_ignored(path)
    if not path then return false end
    for _, ignore_str in ipairs(M.ignore) do
        if path:find(ignore_str, 1, true) then return true end
    end
    return false
end

local function active_path()
    local win = vis.win
    return win and win.file.path
end

local function history_index(path)
    for index, entry in ipairs(history) do
        if entry == path then return index end
    end
end

local function record_visit(path, keep_order)
    if not path or path == current_path or is_ignored(path) then return end
    local index = history_index(path)
    if not keep_order or not index then
        if index then table.remove(history, index) end
        table.insert(history, 1, path)
        if #history > M.history_limit then table.remove(history) end
    end
    previous_path, current_path = current_path, path
end

local function remember_file()
    if not jumping then record_visit(active_path()) end
end

local function reopen_file(path)
    if path:find("[*?%[{$`;&|<>()\n]") then
        -- Vis 0.9 sends patterns to vis-open using a shell command.
        if path:find("[%s*]$") then
            vis:info("This filename cannot be reopened with :e")
            return
        end
        path = "'" .. path:gsub("'", [['\'']]) .. "'${0:+}"
    end

    local escaped = path:gsub('[\\"]', "\\%0")
    vis:command('e "' .. escaped .. '"')
end

local function focus_or_reopen(path)
    for win in vis:windows() do
        if win.file.path == path then
            vis.win = win
            return
        end
    end
    reopen_file(path)
end

local function jump_to(path)
    if not path then return end

    -- Reopening a file can emit WIN_OPEN before the command returns.
    jumping = true
    local ok, err = pcall(focus_or_reopen, path)
    jumping = false
    if not ok then error(err, 0) end

    local opened_path = active_path()
    record_visit(opened_path, opened_path == path)
end

local function jump_by(offset)
    local index = history_index(current_path)
    if index then jump_to(history[index + offset]) end
end

local function take_count()
    local count = vis.count
    vis.count = nil
    return count
end

local function switch_file()
    remember_file()
    local count = take_count()
    if count ~= nil then
        jump_by(count)
        return 0
    end

    local target = previous_path
    if not active_path() then target = current_path end
    if target ~= nil then
        jump_to(target)
    else
        vis:info("No previous file")
    end
    return 0
end

local function move_history(direction)
    remember_file()
    local count = take_count() or 1
    local offset = direction * count

    local index = history_index(current_path)
    if not index then return 0 end

    local target_index = index + offset
    if target_index < 1 or target_index > #history then
        if offset < 0 then
            vis:info("No next file")
        else
            vis:info("No previous file")
        end
        return 0
    end

    jump_by(offset)
    return 0
end

vis.events.subscribe(vis.events.WIN_OPEN, remember_file)
vis.events.subscribe(vis.events.UI_DRAW, remember_file)

--- Prefix msg with the plugin tag "|@<progname>| ".
--- Guarantees that the very first character after "|@<progname>| " is lowercase.
--- Guarantees "|@<progname>| " only appears once per call.
--- @return string tagged message
--- @param msg string message text (embedded tags are stripped first)
local function h(msg)
    local tag = string.format("|@%s| ", progname)
    --- Escape every Lua magic character so the tag matches literally.
    local tag_pattern = tag:gsub("[%^%$%(%)%.%[%]%*%+%-%?]", "%%%1")
    --- Strip embedded tags from msg BEFORE prepending our own.
    msg = (msg:gsub(tag_pattern, "")) -- parens: drop gsub's match count
    return string.format("%s%s%s", tag, msg:sub(1, 1):lower(), msg:sub(2))
end

for _, key in ipairs(alternate_keys) do
    vis:map(
        vis.modes.NORMAL,
        key,
        switch_file,
        h("Toggle between the last two files, or go back by count")
    )
end

vis:map(
    vis.modes.NORMAL,
    "[f",
    function() return move_history(1) end,
    h("Go back in file history")
)

vis:map(
    vis.modes.NORMAL,
    "]f",
    function() return move_history(-1) end,
    h("Go forward in file history")
)

return M
