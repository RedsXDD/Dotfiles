---@diagnostic disable: redundant-parameter
local progname = ...
local cache_home = os.getenv("XDG_CACHE_HOME") or os.getenv("HOME") .. "/.cache"
local default_mru_path = cache_home .. "/vis/mru"
local M = {
    preview_command = "bat -n --theme ansi --color=always",
    mru_filepath = default_mru_path,
    tv_path = "tv",
    tv_args = "",
    history = 2000,
}

---@return string?
---@param path string
local function dirname(path)
    return path:match("(.+)[/\\]") -- returns nil if no separator found
end

local function create_mru_directory()
    local dir = dirname(M.mru_filepath) or dirname(default_mru_path)
    if not dir then return end
    local safe_dir = dir:gsub("'", "'\\''")
    if not os.execute("test -d '" .. safe_dir .. "' >/dev/null 2>&1") then
        os.execute("mkdir -p '" .. safe_dir .. "' >/dev/null 2>&1")
    end
end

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
    return string.format("%s%s%s", tag, msg:sub(1, 1):upper(), msg:sub(2))
end

---@noreturn
---@param msg string
local function info(msg) vis:info(h(msg)) end
local function read_mru()
    local mru = {}
    local f = io.open(M.mru_filepath, "r")
    if not f then return mru end
    for line in f:lines() do
        table.insert(mru, line)
    end
    f:close()
    return mru
end

local function write_mru(win)
    local new_mru = {}
    local file_path = win.file and win.file.path
    if not file_path then return end
    create_mru_directory()
    local mru = read_mru()
    for _, path in ipairs(mru) do
        if path ~= file_path then table.insert(new_mru, path) end
    end

    table.insert(new_mru, 1, file_path)
    if #new_mru > M.history then
        local truncated = {}
        for i = 1, M.history do
            truncated[i] = new_mru[i]
        end
        new_mru = truncated
    end

    local f = io.open(M.mru_filepath, "w")
    if not f then return end
    for _, path in ipairs(new_mru) do
        f:write(path .. "\n")
    end
    f:close()
end

local function tvmru(argv)
    local f = io.open(M.mru_filepath, "r")
    if not f then
        info("MRU file not found. Open some files first.")
        return
    end
    local first_line = f:read("*l")
    f:close()

    if not first_line then
        info("MRU file is empty. Open some files first.")
        return
    end

    local home = os.getenv("HOME")
    assert(home, "What?")
    local output = {}
    local command = table.concat({
        M.tv_path,
        M.tv_args,
        table.concat(argv, " "),
        "--no-remote",
        "--no-status-bar",
        "--layout landscape",
        "--results-border none",
        "--input-border none",
        "--preview-border none",
        "--input-header 'Most Recent Files'",
        string.format([[--preview-command "%s '{}'"]], M.preview_command),
        string.format("--source-command='cat %s'", M.mru_filepath),
        string.format(
            "--source-display '{replace:s/%s/~/}'",
            home:gsub("/", "\\/")
        ),
    }, " ")

    local file = io.popen(command)
    if not file then
        info("Failed to execute tv command.")
        return
    end

    for line in file:lines() do
        table.insert(output, line)
    end
    local _, _, status = file:close()

    -- TODO: support :split and :vsplit.
    if status == 0 and #output > 0 then
        local selected_file = output[1]
        local action = "e"
        vis:feedkeys(string.format(":%s '%s'<Enter>", action, selected_file))
        vis:feedkeys("<vis-redraw>")
        return
    end

    if status == 1 then
        local errmsg = "No match. Command exited with return value %i."
        info(string.format(errmsg, status))
        return
    end

    if status == 2 then
        local errmsg = "Error. Command exited with return value %i."
        info(string.format(errmsg, status))
        return
    end

    if status == 130 then
        local errmsg = "Interrupted. Command exited with return value %i"
        info(string.format(errmsg, status))
        return
    end

    info(string.format("Unknown exit status %i.", status))
    vis:feedkeys("<vis-redraw>")
    return true
end

vis.events.subscribe(vis.events.WIN_OPEN, write_mru)
vis:command_register(
    "tvmru",
    tvmru,
    h("Select file to open from MRU with television (tv)")
)

return M
