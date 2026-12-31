local progname = ...
local M = {
    preview_command = "bat -n --theme ansi --color=always",
    tv_path = "tv",
    tv_args = "",
}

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

---@noreturn
---@param msg string
local function info(msg) vis:info(h(msg)) end

local function tv(argv)
    local dir --[[@as string]]
    local tv_path = M.tv_path
    local source_cmd = "find -L -H . -type f"
    if argv[1] == "--search-path" then
        table.remove(argv, 1)
        dir = table.remove(argv, 1)
        source_cmd = "find -L -H " .. dir .. " -type f"
    end

    local path
    local pwd = os.getenv("PWD")
    assert(pwd, "What?")
    if dir then path = dir:gsub("/", "\\/") end
    if dir and not path:match("/$") then path = path .. "\\/" end
    if not path then path = pwd:gsub("/", "\\/") end

    local output = {}
    local command = table.concat({
        tv_path,
        M.tv_args,
        table.concat(argv, " "),
        "--no-remote",
        "--no-status-bar",
        "--layout landscape",
        "--results-border none",
        "--input-border none",
        "--preview-border none",
        "--input-header 'Files'",
        string.format([[--preview-command "%s '{}'"]], M.preview_command),
        string.format("--source-command='%s'", source_cmd),
        string.format(
            "--source-display '{replace:s/%s/\\.\\//g|replace:s/\\\\//g|replace:s/\\.\\///}'",
            path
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

    info(string.format("tv-open: Unknown exit status %i.", status))
    vis:feedkeys("<vis-redraw>")

    return true
    ---@diagnostic disable-next-line: redundant-parameter
end

---@diagnostic disable-next-line: redundant-parameter
vis:command_register("tv", tv, h("Select file to open with television (tv)"))

return M
