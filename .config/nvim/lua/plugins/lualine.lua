local M = {}

--- Returns the largest positive numerical index of the given table.
--- If the table has no positive numerical indices, returns 0.
--- This is a reimplementation of the deprecated Lua 5.1 `table.maxn` function.
---@param t table<any, any> The table to inspect. Can contain any key or value types.
---@return number max_index The largest positive numerical index, or 0 if none exist.
---@nodiscard
---@diagnostic disable-next-line: access-invisible
local maxn = table.maxn
    or function(t)
        local max_index = 0 --[[@as number]]
        for k in pairs(t) do
            if type(k) == "number" and k > max_index then max_index = k end
        end
        return max_index
    end

---@noreturn
---@param opts? lualine_opts
function M.lualine_a(opts)
    opts = opts or {} --[[@as lualine_opts]]
    local sections = opts.sections or {}
    local lualine_a = sections.lualine_a or {}
    lualine_a[1] = {
        "mode",
        separator = M.section_separators.abc,
    }
end

---@noreturn
---@param opts? lualine_opts
function M.lualine_b(opts)
    opts = opts or {} --[[@as lualine_opts]]
    local sections = opts.sections or {}
    local lualine_b = sections.lualine_b or {}
    lualine_b[1] = {
        "branch",
        icon = I.misc.branch,
    }
end

---@noreturn
---@param opts? lualine_opts
function M.lualine_cx(opts)
    opts = opts or {} --[[@as lualine_opts]]
    local options = opts.options or {}
    local sections = opts.sections or {}
    local lualine_c = sections.lualine_c or {}
    local lualine_x = sections.lualine_x or {}

    -- HACK: move diagnostics to lualine_x, right beside "diff".
    local diagnostics_config = {}
    for i, comp in ipairs(lualine_c) do
        if comp[1] == "diagnostics" then
            diagnostics_config = lualine_c[i] --[[@as table]]
            table.remove(lualine_c, i)
            break
        end
    end

    for i = #lualine_x, 1, -1 do
        local comp = lualine_x[i] or {}
        if comp[1] == "diff" then
            table.insert(lualine_x, i, diagnostics_config)
            table.insert(lualine_x, i + 2, {
                "progress",
                padding = 1,
                icon = I.misc.file:gsub(" ", ""),
            })
            break
        end
    end

    --[[
        HACK:
            Fix LazyVim.lualine.root_dir directory icon for TTY terminals;
            Fix "filetype" section padding && tty icon;
            Fix LazyVim.lualine.pretty_path section colors.
    ]]
    for i, comp in ipairs(lualine_c) do
        if comp[1] == "filetype" then
            lualine_c[i - 1] = LazyVim.lualine.root_dir(O.is_tty and {
                icon = I.misc.directory_icon:gsub(" ", ""),
            } or nil)

            ---@diagnostic disable-next-line: iter-variable-reassign
            comp = {
                "filetype",
                icon_only = true,
                icons_enabled = not O.is_tty,
                separator = not O.is_tty and "" or "|",
                padding = {
                    left = 1,
                    right = O.is_tty and 1 or 0,
                },
            }

            lualine_c[i + 1] = {
                LazyVim.lualine.pretty_path({
                    directory_hl = "Normal",
                    filename_hl = "Normal",
                }),
                padding = {
                    left = O.is_tty and 1 or 0,
                    right = 1,
                },
            }
            break
        end
    end

    --[[
        HACK:
            Fix improper bg color for Snacks profiler.
            Since we know the profiler is the very first field on lualine_x,
            we will hardcode the fix.
    ]]
    (lualine_x[1] or {}).color = function()
        return {
            fg = (function()
                local prop = "fg"
                local group = "DiagnosticError"

                local hl = vim.api.nvim_get_hl(0, {
                    name = group,
                    link = false,
                    create = false,
                })

                if hl[prop] then return string.format("#%06x", hl[prop]) end
            end)(),
        }
    end

    -- HACK: Fix improper bg color for trouble.nvim statusline integration.
    if
        not O.is_tty
        and vim.g.trouble_lualine
        and LazyVim.has("trouble.nvim")
    then
        local trouble = require("trouble")
        ---@diagnostic disable-next-line: undefined-field
        local symbols = trouble.statusline({
            mode = "symbols",
            groups = {},
            title = false,
            filter = { range = true },
            format = "{kind_icon}{symbol.name:Normal}",
            hl_group = "lualine_c_normal",
        })

        local function get_symbols()
            return symbols
                .get()
                :gsub(" %%", "%%#lualine_c_normal# %%")
                :gsub("%s+$", "")
        end

        lualine_c[maxn(lualine_c)] = {
            symbols and get_symbols,
            cond = function()
                return vim.b.trouble_lualine ~= false and symbols.has()
            end,
        }
    end

    -- HACK: Fix nvim-navic improper padding.
    local lualine_c_maxn = lualine_c[maxn(lualine_c)] or {}
    if lualine_c_maxn[1] == "navic" then
        lualine_c_maxn.padding = { left = 1, right = 0 }
        lualine_c_maxn.navic_opts = { separator = " " }

        -- stylua: ignore start
        local prev_component = lualine_c[maxn(lualine_c) - 1] or {}
        if not options.section_separators and options.section_separators == "" then goto continue end
        if not options.section_separators.right == "" then goto continue end
        if not (prev_component.separator and (prev_component.separator == "" or prev_component.separator.right == "")) then goto continue end
        -- stylua: ignore end

        prev_component.padding = { right = 0 }
        ::continue::
    end
end

---@noreturn
---@param opts? lualine_opts
function M.lualine_y(opts)
    opts = opts or {} --[[@as lualine_opts]]
    local sections = opts.sections or {}
    local lualine_y = sections.lualine_y or {}
    table.insert(lualine_y, {
        "lsp_status",
        padding = 1,
        icon = O.is_tty and "" or nil,
        symbols = O.is_tty and {
            spinner = "",
            done = "",
        } or nil,
    })

    for i, comp in ipairs(lualine_y) do
        if comp[1] == "location" then
            table.remove(lualine_y, i)
            break
        end
    end

    for i, comp in ipairs(lualine_y) do
        if comp[1] == "progress" then
            table.remove(lualine_y, i)
            break
        end
    end
end

---@noreturn
---@param opts? lualine_opts
function M.lualine_z(opts)
    opts = opts or {} --[[@as lualine_opts]]
    local sections = opts.sections or {}
    local lualine_z = sections.lualine_z or {}
    lualine_z[1] = {
        separator = M.section_separators.xyz,
        function() return vim.uv.os_gethostname() .. I.misc.computer end,
    }
end

return {
    "nvim-lualine/lualine.nvim",
    ---@param opts lualine_opts
    opts = function(_, opts)
        ---@diagnostic disable-next-line: deprecated
        vim.uv = vim.uv or vim.loop -- luv binding in 0.9 and 0.10 onwards.

        ---@class lualine_sections
        ---@field lualine_a table[]
        ---@field lualine_b table[]
        ---@field lualine_c table[]
        ---@field lualine_x table[]
        ---@field lualine_y table[]
        ---@field lualine_z table[]

        ---@class lualine_opts
        ---@field options table
        ---@field sections lualine_sections
        opts = opts or {} --[[@as lualine_opts]]
        local options = opts.options or {}
        M.comp_separators = I.lualine.comp_separators
        M.section_separators = I.lualine.section_separators

        options.always_divide_middle = true
        options.icons_enabled = not O.is_tty
        options.component_separators = M.comp_separators
        options.refresh = {
            tabline = math.huge,
            winbar = math.huge,
        }
        options.section_separators = {
            -- For whatever duumb reason left goes to right and right goes to left.
            left = M.section_separators.abc.right,
            right = M.section_separators.xyz.left,
        }

        M.lualine_a(opts)
        M.lualine_b(opts)
        M.lualine_cx(opts)
        M.lualine_y(opts)
        M.lualine_z(opts)

        return opts
    end,
}
