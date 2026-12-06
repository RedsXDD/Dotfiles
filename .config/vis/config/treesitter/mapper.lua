local M = {}
local set = require("utils.style").set_style

--- Recursively resolves links in the syntax or tokens tables.
---@param key string The key to resolve.
---@param is_token boolean Whether the key belongs to the tokens table.
---@param syntax table The syntax table.
---@param tokens table The tokens table.
---@param visited table Table to keep track of visited keys and prevent infinite loops.
---@return table|nil The resolved style options table.
local function resolve(key, is_token, syntax, tokens, visited)
    visited = visited or {}

    -- Prevent infinite loops in case of circular links
    if visited[key] then return nil end
    visited[key] = true

    local current = is_token and tokens[key] or syntax[key]
    if not current and not is_token then
        for k, v in pairs(syntax) do
            if k:lower() == key:lower() then
                current = v
                break
            end
        end
    end

    if not current then return nil end
    if current.link then
        local target = current.link
        if type(target) == "string" then
            if target:sub(1, 1) == "@" then
                return resolve(target, true, syntax, tokens, visited)
            else
                return resolve(target, false, syntax, tokens, visited)
            end
        end
    end

    return current
end

--- Maps the tokens table to the format expected by vis-ts-highlight.
---@param syntax table The syntax table from config/treesitter.lua
---@param tokens table The tokens table from config/tokens.lua
---@return table mapped_styles A table with transformed keys and set_style formatted values.
function M.map(syntax, tokens)
    local ret = {}
    for key, _ in pairs(tokens) do
        local resolved = resolve(key, true, syntax, tokens, {})
        if resolved then
            local style_opts = {}
            for k, v in pairs(resolved) do
                if k == "styles" and type(v) == "table" then
                    for _, style in ipairs(v) do
                        style_opts[style] = true
                    end
                else
                    style_opts[k] = v
                end
            end
            local new_key = key:gsub("^@", ""):lower()
            ret[new_key] = set(style_opts)
        end
    end

    return ret
end

return M
