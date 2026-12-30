---@diagnostic disable: unnecessary-if
local _tl_compat
if (tonumber((_VERSION or ""):match("[%d.]*$")) or 0) < 5.3 then
    local p, m = pcall(require, "compat53.module")
    if p then _tl_compat = m end
end

---@type table
local math = _tl_compat and _tl_compat.math or math
---@type fun(f: function, ...): boolean, any
local pcall = _tl_compat and _tl_compat.pcall or pcall
---@type table
local string = _tl_compat and _tl_compat.string or string
---@type table
local table = _tl_compat and _tl_compat.table or table
---@type fun(v: any): string
local type = type

---@class inspect.Options
---@field depth? integer
---@field newline? string
---@field indent? string
---@field process? fun(item: any, path: any[]): any

---@class Inspect
---@field _VERSION string
---@field _URL string
---@field _DESCRIPTION string
---@field _LICENSE string
---@field KEY table
---@field METATABLE table
---@field inspect fun(root: any, options?: inspect.Options): string
local inspect = { Options = {} }

inspect._VERSION = "inspect.lua 3.1.0"
inspect._URL = "http://github.com/kikito/inspect.lua"
inspect._DESCRIPTION = "human-readable representations of tables"
inspect._LICENSE = [[
  MIT LICENSE

  Copyright (c) 2022 Enrique García Cota

  Permission is hereby granted, free of charge, to any person obtaining a
  copy of this software and associated documentation files (the
  "Software"), to deal in the Software without restriction, including
  without limitation the rights to use, copy, modify, merge, publish,
  distribute, sublicense, and/or sell copies of the Software, and to
  permit persons to whom the Software is furnished to do so, subject to
  the following conditions:

  The above copyright notice and this permission notice shall be included
  in all copies or substantial portions of the Software.

  THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS
  OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF
  MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT.
  IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY
  CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT,
  TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE
  SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
]]

inspect.KEY = setmetatable(
    {},
    { __tostring = function() return "inspect.KEY" end }
)
inspect.METATABLE = setmetatable(
    {},
    { __tostring = function() return "inspect.METATABLE" end }
)

---@type fun(v: any): string
local tostring = tostring
---@type fun(s: string, n: integer): string
local rep = string.rep
---@type fun(s: string, p: string): string, string, ...
local match = string.match
---@type fun(i: integer): string
local char = string.char
---@type fun(s: string, p: string, r: string|table|function): string, integer
local gsub = string.gsub
---@type fun(formatstring: string, ...): string
local fmt = string.format

---@type boolean, table|nil
local sbavailable, stringbuffer = pcall(require, "string.buffer")
---@type fun(): any
local buffnew
---@type fun(buf: any, str: string)
local puts
---@type fun(buf: any): string
local render

if sbavailable then
    buffnew = (stringbuffer or {}).new
    puts = function(buf, str) buf:put(str) end
    render = function(buf) return buf:get() end
else
    buffnew = function() return { n = 0 } end
    puts = function(buf, str)
        buf.n = buf.n + 1
        buf[buf.n] = str
    end
    render = function(buf) return table.concat(buf, "") end
end

---@type fun(t: table, k: any): any
local _rawget
if rawget then
    _rawget = rawget
else
    _rawget = function(t, k) return t[k] end
end

--- Returns the standard next iterator function for a table.
---@return fun(t: table, k?: any): any, any, nil
---@param t table
---@diagnostic disable-next-line: redundant-return-value
local function rawpairs(t) return next, t, nil end

--- Wraps a string in quotes, choosing single or double quotes intelligently.
---@return string
---@param str string
local function smartQuote(str)
    if match(str, '"') and not match(str, "'") then return "'" .. str .. "'" end
    return '"' .. gsub(str, '"', '\\"') .. '"'
end

---@type table<string, string>
local shortControlCharEscapes = {
    ["\a"] = "\\a",
    ["\b"] = "\\b",
    ["\f"] = "\\f",
    ["\n"] = "\\n",
    ["\r"] = "\\r",
    ["\t"] = "\\t",
    ["\v"] = "\\v",
    ["\127"] = "\\127",
}
---@type table<string, string>
local longControlCharEscapes = { ["\127"] = "\127" }
for i = 0, 31 do
    local ch = char(i)
    if not shortControlCharEscapes[ch] then
        shortControlCharEscapes[ch] = "\\" .. i
        longControlCharEscapes[ch] = fmt("\\%03d", i)
    end
end

--- Escapes control characters and backslashes in a string.
---@return string
---@param str string
local function escape(str)
    return (
        gsub(
            gsub(gsub(str, "\\", "\\\\"), "(%c)%f[0-9]", longControlCharEscapes),
            "%c",
            shortControlCharEscapes
        )
    )
end

---@type table<string, boolean>
local luaKeywords = {}
for k in
    ([[ and break do else elseif end false for function goto if
             in local nil not or repeat return then true until while
]]):gmatch("%w+")
do
    luaKeywords[k] = true
end

--- Determines if a string is a valid Lua identifier.
---@return boolean
---@param str string
local function isIdentifier(str)
    return type(str) == "string"
        and not not str:match("^[_%a][_%a%d]*$")
        and not luaKeywords[str]
end

---@type fun(x: number): number
local flr = math.floor

--- Determines if a key is a sequence key (integer >= 1 and <= sequenceLength).
---@return boolean
---@param k any
---@param sequenceLength integer
local function isSequenceKey(k, sequenceLength)
    return type(k) == "number"
        and flr(k) == k
        and 1 <= k
        and k <= sequenceLength
end

---@type table<string, integer>
local defaultTypeOrders = {
    ["number"] = 1,
    ["boolean"] = 2,
    ["string"] = 3,
    ["table"] = 4,
    ["function"] = 5,
    ["userdata"] = 6,
    ["thread"] = 7,
}

--- Sorts keys for consistent output based on type and value.
---@return boolean
---@param a any
---@param b any
local function sortKeys(a, b)
    local ta, tb = type(a), type(b)

    if ta == tb and (ta == "string" or ta == "number") then return a < b end

    local dta = defaultTypeOrders[ta] or 100
    local dtb = defaultTypeOrders[tb] or 100

    return dta == dtb and ta < tb or dta < dtb
end

--- Retrieves sequence and non-sequence keys from a table.
---@return integer[] keys
---@return integer keysLen
---@return integer seqLen
---@param t table
local function getKeys(t)
    local seqLen = 1
    while _rawget(t, seqLen) ~= nil do
        seqLen = seqLen + 1
    end
    seqLen = seqLen - 1

    local keys, keysLen = {}, 0
    for k in rawpairs(t) do
        if not isSequenceKey(k, seqLen) then
            keysLen = keysLen + 1
            keys[keysLen] = k
        end
    end
    table.sort(keys, sortKeys)
    return keys, keysLen, seqLen
end

--- Counts cycles in a table to prevent infinite recursion during inspection.
---@param x any
---@param cycles table<any, integer>
---@param depth integer
local function countCycles(x, cycles, depth)
    if type(x) == "table" then
        if cycles[x] then
            cycles[x] = cycles[x] + 1
        else
            cycles[x] = 1
            if depth > 0 then
                for k, v in rawpairs(x) do
                    countCycles(k, cycles, depth - 1)
                    countCycles(v, cycles, depth - 1)
                end
                countCycles(getmetatable(x), cycles, depth - 1)
            end
        end
    end
end

--- Creates a new path by appending elements to an existing path.
---@return any[]
---@param path any[]
---@param a any
---@param b any
local function makePath(path, a, b)
    local newPath = {}
    local len = #path
    for i = 1, len do
        newPath[i] = path[i]
    end

    newPath[len + 1] = a
    newPath[len + 2] = b

    return newPath
end

--- Recursively processes a table and its contents.
---@return any
---@param process fun(item: any, path: any[]): any
---@param item any
---@param path any[]
---@param visited table<any, any>
local function processRecursive(process, item, path, visited)
    if item == nil then return nil end
    if visited[item] then return visited[item] end

    local processed = process(item, path)
    if type(processed) == "table" then
        local processedCopy = {}
        visited[item] = processedCopy
        local processedKey

        for k, v in rawpairs(processed) do
            processedKey = processRecursive(
                process,
                k,
                makePath(path, k, inspect.KEY),
                visited
            )
            if processedKey ~= nil then
                processedCopy[processedKey] = processRecursive(
                    process,
                    v,
                    makePath(path, processedKey),
                    visited
                )
            end
        end

        local mt = processRecursive(
            process,
            getmetatable(processed),
            makePath(path, inspect.METATABLE),
            visited
        )
        if type(mt) ~= "table" then mt = nil end
        setmetatable(processedCopy, mt)
        processed = processedCopy
    end
    return processed
end

---@class Inspector
---@field buf any
---@field ids table<any, integer>
---@field cycles table<any, integer>
---@field depth integer
---@field level integer
---@field newline string
---@field indent string
local Inspector = {}

---@type table<string, any>
local Inspector_mt = { __index = Inspector }

--- Adds indentation and newline to the buffer.
---@param inspector Inspector
local function tabify(inspector)
    puts(
        inspector.buf,
        inspector.newline .. rep(inspector.indent, inspector.level)
    )
end

--- Gets a unique ID for a value to track cycles.
---@return string
---@param self Inspector
---@param v any
function Inspector.getId(self, v)
    local id = self.ids[v]
    local ids = self.ids
    if not id then
        local tv = type(v)
        id = (ids[tv] or 0) + 1
        ids[v], ids[tv] = id, id
    end
    return tostring(id)
end

--- Writes the string representation of a value to the buffer.
---@param self Inspector
---@param v any
function Inspector.putValue(self, v)
    local buf = self.buf
    local tv = type(v)
    if tv == "string" then
        puts(buf, smartQuote(escape(v)))
    elseif
        tv == "number"
        or tv == "boolean"
        or tv == "nil"
        or tv == "cdata"
        or tv == "ctype"
    then
        puts(buf, tostring(v))
    elseif tv == "table" and not self.ids[v] then
        local t = v

        if t == inspect.KEY or t == inspect.METATABLE then
            puts(buf, tostring(t))
        elseif self.level >= self.depth then
            puts(buf, "{...}")
        else
            if self.cycles[t] > 1 then puts(buf, fmt("<%d>", self:getId(t))) end

            local keys, keysLen, seqLen = getKeys(t)

            puts(buf, "{")
            self.level = self.level + 1

            for i = 1, seqLen + keysLen do
                if i > 1 then puts(buf, ",") end
                if i <= seqLen then
                    puts(buf, " ")
                    self:putValue(t[i])
                else
                    local k = keys[i - seqLen]
                    tabify(self)
                    if
                        isIdentifier(k --[[@as string]])
                    then
                        puts(buf, k)
                    else
                        puts(buf, "[")
                        self:putValue(k)
                        puts(buf, "]")
                    end
                    puts(buf, " = ")
                    self:putValue(t[k])
                end
            end

            local mt = getmetatable(t)
            if type(mt) == "table" then
                if seqLen + keysLen > 0 then puts(buf, ",") end
                tabify(self)
                puts(buf, "<metatable> = ")
                self:putValue(mt)
            end

            self.level = self.level - 1

            if keysLen > 0 or type(mt) == "table" then
                tabify(self)
            elseif seqLen > 0 then
                puts(buf, " ")
            end

            puts(buf, "}")
        end
    else
        puts(buf, fmt("<%s %d>", tv, self:getId(v)))
    end
end

--- Generates a human-readable string representation of a given object.
---@return string
---@param root any
---@param options? inspect.Options
function inspect.inspect(root, options)
    options = options or {}

    local depth = options.depth or math.huge --[[@as integer]]
    local newline = options.newline or "\n"
    local indent = options.indent or "  "
    local process = options.process

    if process then root = processRecursive(process, root, {}, {}) end

    local cycles = {}
    countCycles(root, cycles, depth)

    local inspector = setmetatable({
        buf = buffnew(),
        ids = {},
        cycles = cycles,
        depth = depth,
        level = 0,
        newline = newline,
        indent = indent,
    }, Inspector_mt)

    inspector:putValue(root)

    return render(inspector.buf) --[[@as string]]
end

setmetatable(inspect, {
    --- Gets a human-readable representation of the given object.
    ---
    --- @see https://github.com/kikito/inspect.lua
    --- @see https://github.com/mpeterv/vinspect
    ---@return string
    ---@param root any
    ---@param options? inspect.Options
    __call = function(_, root, options) return inspect.inspect(root, options) end,
})

return inspect
