local cache_home = os.getenv("XDG_CACHE_HOME") or os.getenv("HOME") .. "/.cache"
local plug = require("plugins/vis-plug")
local mapper = require("config/treesitter/mapper")
local syntax = require("config/treesitter/syntax").get()
local tokens = require("config/treesitter/tokens").get()
local st = plug.plugins.st or { styles = {} }
local treesitter = plug.plugins.treesitter or { styles = {} }
treesitter.max_size = 512 * 1024 -- fall back to lpeg on bigger files

for k, v in pairs(mapper.map(syntax, tokens)) do
    local key_str = tostring(k)
    assert(
        not key_str:match("^@"),
        "mapper.map() failed: key '" .. key_str .. "' still has an '@' prefix"
    )
    if key_str:match("^lsp%.") then
        -- Strip the "lsp." prefix (4 characters long, so we start from index 5)
        local st_key = key_str:sub(5)
        assert(
            not st_key:match("^lsp%."),
            "ST key shouldn't have an 'lsp.' prefix: " .. st_key
        )
        st.styles[st_key] = v
    else
        assert(
            not key_str:match("^lsp%."),
            "Treesitter key shouldn't have an 'lsp.' prefix: " .. key_str
        )
        treesitter.styles[key_str] = v
    end
end

vis.events.subscribe(vis.events.INIT, function()
    local ts_highlight_dir = cache_home .. "/vis-plug/plugins/vis-ts-highlight"
    local file = io.popen(ts_highlight_dir .. "/ts.so", "r")
    if not file then
        vis:command("!make -C " .. ts_highlight_dir)
        local file_post = io.popen(ts_highlight_dir .. "/ts.so", "r")
        if not file_post then
            vis:info("Failed to build ts.so file.")
            return
        end
        file_post:close()
    end

    if file then file:close() end
end)
