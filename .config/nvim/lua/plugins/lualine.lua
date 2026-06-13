return {
    "nvim-lualine/lualine.nvim",
    event = "VeryLazy",
    opts = function(_, opts)
        vim.uv = vim.uv or vim.loop -- luv binding in 0.9 and 0.10 onwards.

        local options = opts.options
        local lualine_a = opts.sections.lualine_a
        -- local lualine_b = opts.sections.lualine_b
        local lualine_c = opts.sections.lualine_c
        local lualine_x = opts.sections.lualine_x
        local lualine_y = opts.sections.lualine_y
        local lualine_z = opts.sections.lualine_z
        local comp_separators = ConfigUtils.icons.lualine.comp_separators
        local section_separators = ConfigUtils.icons.lualine.section_separators

        options.always_divide_middle = true
        options.icons_enabled = not ConfigUtils.is_tty
        options.component_separators = comp_separators
        options.section_separators = {
            -- For whatever duumb reason left goes to right and right goes to left.
            left = section_separators.abc.right,
            right = section_separators.xyz.left,
        }

        lualine_a[1] = {
            "mode",
            separator = section_separators.abc,
        }

        for i, comp in ipairs(lualine_y) do
            if comp[1] == "location" then table.remove(lualine_y, i) end
            if comp[1] == "progress" then comp.padding = 1 end
        end

        table.insert(lualine_y, {
            "lsp_status",
            padding = { left = 0, right = 1 },
            icon = ConfigUtils.is_tty and "" or nil,
            symbols = ConfigUtils.is_tty and {
                spinner = "",
                done = "",
            } or nil,
        })

        lualine_z[1] = {
            separator = section_separators.xyz,
            function()
                return vim.uv.os_gethostname()
                    .. ConfigUtils.icons.misc.computer
            end,
        }

        -- HACK: move diagnostics to lualine_x, right beside "diff".
        local diagnostics_config = {}
        for i, comp in ipairs(lualine_c) do
            if comp[1] == "diagnostics" then
                diagnostics_config = lualine_c[i]
                table.remove(lualine_c, i)
                break
            end
        end

        for i = #lualine_x, 1, -1 do
            local comp = lualine_x[i]
            if comp[1] == "diff" then
                table.insert(lualine_x, i, diagnostics_config)
                break
            end
        end

        --[[
        --  HACK:
        --  Fix LazyVim.lualine.root_dir directory icon for TTY terminals;
        --  Fix "filetype" section padding && tty icon;
        --  Fix LazyVim.lualine.pretty_path section colors.
        --]]
        for i, comp in ipairs(lualine_c) do
            if comp[1] == "filetype" then
                lualine_c[i - 1] =
                    LazyVim.lualine.root_dir(ConfigUtils.is_tty and {
                        icon = ConfigUtils.icons.misc.directory_icon:gsub(
                            " ",
                            ""
                        ),
                    } or nil)

                comp = {
                    "filetype",
                    icon_only = true,
                    icons_enabled = not ConfigUtils.is_tty,
                    separator = not ConfigUtils.is_tty and "" or "|",
                    padding = {
                        left = 1,
                        right = ConfigUtils.is_tty and 1 or 0,
                    },
                }

                lualine_c[i + 1] = {
                    LazyVim.lualine.pretty_path({
                        directory_hl = "Normal",
                        filename_hl = "Normal",
                    }),
                    padding = {
                        left = ConfigUtils.is_tty and 1 or 0,
                        right = 1,
                    },
                }
                break
            end
        end

        --[[
        -- HACK:
        --  Fix improper bg color for Snacks profiler.
        --  Since we know the profiler is the very first field on lualine_x,
        --  we will hardcode the fix.
        --]]
        lualine_x[1].color = function()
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
            not ConfigUtils.is_tty
            and vim.g.trouble_lualine
            and LazyVim.has("trouble.nvim")
        then
            local trouble = require("trouble")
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

            lualine_c[table.maxn(lualine_c)] = {
                symbols and get_symbols,
                cond = function()
                    return vim.b.trouble_lualine ~= false and symbols.has()
                end,
            }
        end

        -- HACK: Fix nvim-navic improper padding.
        if lualine_c[table.maxn(lualine_c)][1] == "navic" then
            lualine_c[table.maxn(lualine_c)].padding = 0
            lualine_c[table.maxn(lualine_c)].navic_opts = { separator = "" }

            -- stylua: ignore start
            local prev_component = lualine_c[table.maxn(lualine_c) - 1]
            if not options.section_separators and options.section_separators == "" then goto continue end
            if not options.section_separators.right == "" then goto continue end
            if not (prev_component.separator and (prev_component.separator == "" or prev_component.separator.right == "")) then goto continue end
            -- stylua: ignore end

            prev_component.padding = { right = 0 }
            ::continue::
        end

        return opts
    end,
}
