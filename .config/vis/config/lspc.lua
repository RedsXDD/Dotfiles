-- HACK: Inform LuaLS that `vis` is injected at runtime
require("vis")
---@type any
_G.vis = _G.vis

local plug = require("plugins/vis-plug")
local lspc = plug.plugins.lspc or {}
lspc.ls_map = lspc.ls_map or {}
lspc.universal_root_globs = { ".git" }
lspc.autoconfirm_edits = true -- renames without asking.
lspc.highlight_diagnostics = "range" -- color the problem, not the line number.
lspc.navwin_layout = "vl" -- the default "vr" draws symbols over the buffer.
lspc.menu_cmd = "vis-menu -b"
lspc.confirm_cmd = "vis-menu -b"

local servers = {
    {
        syntaxes = { "lua" },
        name = "emmylua_ls",
        cmd = "emmylua_ls",
        roots = {
            ".emmyrc.json",
            ".luarc.json",
            ".luarc.jsonc",
            ".luacheckrc",
            ".stylua.toml",
            "stylua.toml",
            "selene.toml",
            "selene.yml",
        },
    },
    {
        syntaxes = { "ansi_c", "cpp" },
        name = "clangd",
        cmd = "clangd",
        roots = {
            ".clangd",
            ".clang-tidy",
            ".clang-format",
            "compile_commands.json",
            "compile_flags.txt",
            "configure.ac",
        },
    },
}

---@return string
---@param prog string
local function bin(prog)
    if os.execute("type " .. prog .. " >/dev/null 2>/dev/null") then
        return prog
    end

    local data_home = os.getenv("XDG_DATA_HOME")
        or os.getenv("HOME") .. "/.local/share"
    local mason_bin = data_home .. "/nvim/mason/bin"
    local mason_path = mason_bin .. "/" .. prog
    if os.execute("type " .. mason_path .. " >/dev/null 2>/dev/null") then
        return mason_path
    end

    return ""
end

for _, server in ipairs(servers) do
    if server.cmd ~= nil then server.cmd = bin(server.cmd) end
    if server.cmd == "" then goto continue end
    for _, syntax in ipairs(server.syntaxes) do
        lspc.ls_map[syntax] = server
    end
    ::continue::
end

local normal = vis.modes.NORMAL
for _, key in ipairs({ " D", "<M-C-k>", " n", " N" }) do
    vis:unmap(normal, key)
end

vis:map(
    normal,
    "gy",
    function() vis:command("lspc-typeDefinition") end,
    "lspc: jump to t[y]pe definition"
)

vis:map(
    normal,
    "gK",
    function() vis:command("lspc-signature-help") end,
    "lspc: signature help"
)

-- Inspired by LazyVim.
vis:map(
    normal,
    "]d",
    function() vis:command("lspc-next-diagnostic") end,
    "lspc: jump to the next available diagnostic"
)

vis:map(
    normal,
    "[d",
    function() vis:command("lspc-prev-diagnostic") end,
    "lspc: jump to the previous available diagnostic"
)

-- Rename, the name under the cursor already typed.
vis:map(normal, " cr", function()
    local file = vis.win.file
    local range = file:text_object_word(vis.win.selection.pos)
    local word = range and file:content(range) or ""
    vis:feedkeys(":lspc-rename " .. (word:match("^[%w_]+$") or ""))
end, "lspc: rename")
