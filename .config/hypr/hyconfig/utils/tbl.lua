-- Reference: https://github.com/neovim/neovim/blob/master/runtime/lua/vim/shared.lua
local M = {}
setmetatable({}, M._empty_dict_mt)

--- Filter a table using a predicate function
---
---@generic T
---@param func fun(value: T): boolean (function) Function
---@param t table<any, T> (table) Table
---@return T[] (table) Table of filtered values
function M.tbl_filter(func, t)
    local rettab = {}
    for _, entry in pairs(t) do
        if func(entry) then table.insert(rettab, entry) end
    end
    return rettab
end

local function tbl_isempty(t)
    assert(type(t) == "table", string.format("Expected table, got %s", type(t)))
    return next(t) == nil
end

local function tbl_islist(t)
    if type(t) ~= "table" then return false end

    local count = 0
    for k, _ in pairs(t) do
        if type(k) == "number" then
            count = count + 1
        else
            return false
        end
    end

    if count > 0 then
        return true
    else
        return getmetatable(t) ~= M._empty_dict_mt
    end
end

local function can_merge(v)
    return type(v) == "table" and (tbl_isempty(v) or not tbl_islist(v))
end

local function tbl_extend(behavior, deep_extend, ...)
    if behavior ~= "error" and behavior ~= "keep" and behavior ~= "force" then
        error('invalid "behavior": ' .. tostring(behavior))
    end

    if select("#", ...) < 2 then
        error(
            "wrong number of arguments (given "
                .. tostring(1 + select("#", ...))
                .. ", expected at least 3)"
        )
    end

    local ret = {}
    if getmetatable(select(1, ...)) == M._empty_dict_mt then ret = {} end

    for i = 1, select("#", ...) do
        local tbl = select(i, ...)
        if tbl then
            for k, v in pairs(tbl) do
                if deep_extend and can_merge(v) and can_merge(ret[k]) then
                    ret[k] = tbl_extend(behavior, true, ret[k], v)
                elseif behavior ~= "force" and ret[k] ~= nil then
                    if behavior == "error" then
                        error("key found in more than one map: " .. k)
                    end -- Else behavior is "keep".
                else
                    ret[k] = v
                end
            end
        end
    end
    return ret
end

--- Merges two or more tables recursively.
---
--- Only |lua-dict| tables are merged recursively; |lua-list| tables are treated as opaque values
--- (overwritten instead of merged). That is convenient for merging default/user configurations
--- where lists typically should not be merged together.
---
--- Example:
--- ```lua
--- -- Set `config.settings.…` without worrying about whether intermediate dicts exist.
--- local config = { settings = { tailwindCSS = { foo = 'bar' } } }
--- local merged = vim.tbl_deep_extend('force',
---   config,
---   { settings = { tailwindCSS = { experimental = { configFile = '/my/config.json' } } } }
--- )
--- vim.print(merged)
--- ```
---
---@generic T1: table
---@generic T2: table
---@param behavior 'error'|'keep'|'force'|fun(key:any, prev_value:any?, value:any): any Decides what to do if a key is found in more than one map:
---      - "error": raise an error
---      - "force": use value from the rightmost map
---      - "keep":  use value from the leftmost map
---      - If a function, it receives the current key, the previous value in the currently merged table (if present), the current value and should
---        return the value for the given key in the merged table.
---@param ... T2 Two or more tables
---@return T1|T2 (table) Merged table
function M.deep_extend(behavior, ...) return tbl_extend(behavior, true, ...) end

return M
