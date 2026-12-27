--[[
    NOTE:
    Yes i wrote this all with AI so what?
    this shit contains so much nesting i better not touch it myself ever.
    This module converts Neovim-style highlight tables (like those used in Neopywal.nvim for nvim_set_hl())
    from syntax.lua, treesitter.lua, and lsp.lua into a format readable by vis-ts-highlight and vis-semantic-tokens.
    Key features:
    - 1. Recursively resolves 'link' chains (e.g., LSP -> Treesitter -> Syntax).
    - 2. Discards any highlight groups with unresolved links to keep the output clean.
    - 3. Translates 'bg', 'fg', and 'styles' tables into vis-compatible comma-separated
         strings (e.g., "back:#xxx,fore:#yyy,bold,italics"), automatically correcting
         "italic" to "italics" as required by vis.
    - 4. Strips "@", "@lsp.", "@lsp.type." and "@lsp.typemod." prefixes and lowercases all output keys for compatibility with both plugins from above.
    - 5. Caches the resolved tables to prevent redundant parsing on subsequent calls.
]]

local M = {}
M.get = {}

local ts_cache = nil
local st_cache = nil

--- Resolves a style definition to a vis-compatible string.
--- Follows 'link' chains and returns nil for unresolved links.
local function resolve_style(key, ref_map, C, visited)
    visited = visited or {}

    -- Prevent infinite loops in case of circular links
    if visited[key] then return nil end
    visited[key] = true

    local val = ref_map[key]
    if not val then return nil end

    -- If it's a link, follow it recursively
    if val.link then return resolve_style(val.link, ref_map, C, visited) end

    local parts = {}

    if val.bg then table.insert(parts, "back:" .. tostring(val.bg)) end
    if val.fg then table.insert(parts, "fore:" .. tostring(val.fg)) end

    if val.styles and type(val.styles) == "table" then
        local style_parts = {}
        for _, style in ipairs(val.styles) do
            local s = style
            -- vis uses "italics", not "italic"
            if s == "italic" then s = "italics" end
            table.insert(style_parts, s)
        end
        if #style_parts > 0 then
            -- Append styles at the end of the parse construction
            table.insert(parts, table.concat(style_parts, ","))
        end
    end

    -- If no parts were generated, return empty string (valid in vis for "no style")
    if #parts == 0 then return "" end
    return table.concat(parts, ",")
end

--- Generates and caches the treesitter styles.
--- @param C table The color palette.
--- @param U table The utility module.
--- @param O table The options table.
--- @return table resolved_ts A table of vis-compatible style strings.
function M.get.ts(C, U, O)
    if ts_cache ~= nil then
        return ts_cache --[[@as table]]
    end

    local syntax = require("themes/neopywal.syntax").get(C, U, O)
    local treesitter = require("themes/neopywal.treesitter").get(C, U, O)

    -- Combine syntax and treesitter maps so treesitter can link to syntax
    local combined_map = {}
    for k, v in pairs(syntax) do
        combined_map[k] = v
    end
    for k, v in pairs(treesitter) do
        combined_map[k] = v
    end

    local resolved = {}
    for k in pairs(treesitter) do
        local vis_str = resolve_style(k, combined_map, C)
        if vis_str then
            -- Remove '@' prefix and lowercase the key
            local vis_key = k:gsub("^@", ""):lower()
            resolved[vis_key] = vis_str
        else
            -- Delete the associated key-value pair where the link was originally present
            treesitter[k] = nil
        end
    end

    ts_cache = resolved
    return resolved
end

--- Generates and caches the LSP semantic token styles.
--- @param C table The color palette.
--- @param U table The utility module.
--- @param O table The options table.
--- @return table resolved_st A table of vis-compatible style strings.
function M.get.st(C, U, O)
    if st_cache ~= nil then
        return st_cache --[[@as table]]
    end

    -- Ensure ts_cache is built first (also builds combined_map dependencies)
    M.get.ts(C, U, O)

    local syntax = require("themes/neopywal.syntax").get(C, U, O)
    local treesitter = require("themes/neopywal.treesitter").get(C, U, O)
    local lsp = require("themes/neopywal.lsp").get(C, U, O)

    -- Combine all maps so lsp can link to treesitter or syntax if needed
    local combined_map = {}
    for k, v in pairs(syntax) do
        combined_map[k] = v
    end
    for k, v in pairs(treesitter) do
        combined_map[k] = v
    end
    for k, v in pairs(lsp) do
        combined_map[k] = v
    end

    local resolved = {}
    for k in pairs(lsp) do
        local vis_str = resolve_style(k, combined_map, C)
        if vis_str then
            local vis_key = k:lower()
            vis_key = vis_key:gsub("^@lsp%.typemod%.", "")
            vis_key = vis_key:gsub("^@lsp%.type%.", "")
            vis_key = vis_key:gsub("^@lsp%.", "")
            resolved[vis_key] = vis_str
        else
            -- Delete the associated key-value pair where the link was originally present
            lsp[k] = nil
        end
    end

    st_cache = resolved
    return resolved
end

return M
