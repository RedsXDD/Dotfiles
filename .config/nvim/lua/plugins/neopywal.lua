local neopywal_path = os.getenv("HOME") .. "/Projects/neopywal.nvim"
vim.g.neopywal_debug = false
return {
    {
        "mawkler/modicator.nvim",
        event = "LazyFile",
        cond = not O.is_tty,
        dependencies = { dir = neopywal_path },
        init = function()
            vim.o.cursorline = true
            vim.o.number = true
            vim.o.termguicolors = true
        end,
        opts = {
            show_warnings = true,
            integration = {
                lualine = {
                    enabled = true,
                    mode_section = "a",
                    highlight = "bg",
                },
            },
        },
    },
    {
        "nvim-lualine/lualine.nvim",
        opts = function(_, opts)
            local has_neopywal, neopywal_lualine =
                pcall(require, "neopywal.theme.plugins.lualine")
            if not has_neopywal then return end

            neopywal_lualine.setup({
                mode_colors = {
                    command = "color2",
                    replace = "color3",
                    terminal = "color1",
                },
            })

            opts.options.theme = "neopywal"
            return opts
        end,
    },
    {
        "akinsho/bufferline.nvim",
        opts = function(_, opts)
            local has_neopywal, neopywal =
                pcall(require, "neopywal.theme.plugins.bufferline")
            if not has_neopywal then return opts end
            opts.highlights = neopywal.setup()
        end,
    },
    {
        dir = neopywal_path,
        name = "neopywal",
        lazy = false,
        priority = 1000,
        opts = {
            use_palette = "wallust",
            transparent_background = false,
            dim_inactive = true,
            show_end_of_buffer = false,
            show_split_lines = false,
            default_plugins = false,
            custom_colors = {
                all = function(C) return { type = C.color14 } end,
            },
            styles = {
                comments = { "bold", "italic" },
                functions = { "italic" },
            },
            plugins = {
                dap = true,
                dap_ui = true,
                flash = true,
                grug_far = true,
                lazy = true,
                lsp = true,
                markdown = true,
                mason = true,
                navic = true,
                neotest = true,
                noice = true,
                octo = true,
                symbols_outline = true,
                todo_comments = true,
                treesitter = true,
                trouble = true,
                ufo = true,
                which_key = true,
                yanky = true,
                ts_context = {
                    enabled = true,
                    dim_background = true,
                },
                snacks = {
                    enabled = true,
                    style = "nvchad",
                },
                mini = {
                    completion = true,
                    diff = true,
                    files = true,
                    hipatterns = true,
                    icons = true,
                    jump = true,
                    jump2d = true,
                    surround = true,
                    trailspace = {
                        enabled = true,
                        color = {
                            bg = "none",
                            fg = "color1",
                        },
                    },
                    indentscope = {
                        enabled = true,
                        scope_color = function(C) return C.color4 end,
                    },
                },
            },
            custom_highlights = {
                all = function(C)
                    local U = require("neopywal.utils.color")
                    return {
                        NormalMode = {
                            bg = C.cursorline,
                            fg = C.color4,
                            styles = { "bold", "italic" },
                        },
                        VisualMode = {
                            bg = C.cursorline,
                            fg = C.color5,
                            styles = { "bold", "italic" },
                        },
                        InsertMode = {
                            bg = C.cursorline,
                            fg = C.color6,
                            styles = { "bold", "italic" },
                        },
                        CommandMode = {
                            bg = C.cursorline,
                            fg = C.color2,
                            styles = { "bold", "italic" },
                        },
                        ReplaceMode = {
                            bg = C.cursorline,
                            fg = C.color3,
                            styles = { "bold", "italic" },
                        },
                        TerminalMode = {
                            bg = C.cursorline,
                            fg = C.color1,
                            styles = { "bold", "italic" },
                        },
                        SelectMode = { link = "VisualMode" },
                        TerminalNormalMode = { link = "NormalMode" },
                        BiscuitColor = { link = "LspInlayHint" },
                        SnacksPickerInput = { bg = C.background },
                        BlinkCmpDoc = { link = "Pmenu" },
                        BlinkCmpDocBorder = { link = "Pmenu" },
                        BlinkCmpDocSeparator = { link = "BlinkCmpDocBorder" },
                        SnacksPickerInputBorder = {
                            bg = C.background,
                            fg = C.background,
                        },
                        BlinkCmpKindArray = {
                            bg = C.special,
                            fg = C.background,
                        },
                        BlinkCmpKindBoolean = {
                            bg = C.boolean,
                            fg = C.background,
                        },
                        BlinkCmpKindClass = { bg = C.type, fg = C.background },
                        BlinkCmpKindColor = {
                            bg = C.constant,
                            fg = C.background,
                        },
                        BlinkCmpKindConstant = {
                            bg = C.constant,
                            fg = C.background,
                        },
                        BlinkCmpKindConstructor = {
                            bg = C.special,
                            fg = C.background,
                        },
                        BlinkCmpKindEnum = { bg = C.type, fg = C.background },
                        BlinkCmpKindEnumMember = {
                            bg = C.constant,
                            fg = C.background,
                        },
                        BlinkCmpKindEvent = { bg = C.type, fg = C.background },
                        BlinkCmpKindField = { bg = C.func, fg = C.background },
                        BlinkCmpKindFile = { bg = C.color4, fg = C.background },
                        BlinkCmpKindFolder = {
                            bg = C.color4,
                            fg = C.background,
                        },
                        BlinkCmpKindFunction = {
                            bg = C.func,
                            fg = C.background,
                        },
                        BlinkCmpKindInterface = {
                            bg = C.variable,
                            fg = C.background,
                        },
                        BlinkCmpKindKey = { bg = C.func, fg = C.background },
                        BlinkCmpKindKeyword = {
                            bg = C.keyword,
                            fg = C.background,
                        },
                        BlinkCmpKindMacro = {
                            bg = C.preproc,
                            fg = C.background,
                        },
                        BlinkCmpKindMethod = { bg = C.func, fg = C.background },
                        BlinkCmpKindModule = {
                            bg = C.include,
                            fg = C.background,
                        },
                        BlinkCmpKindNamespace = {
                            bg = C.include,
                            fg = C.background,
                        },
                        BlinkCmpKindNull = { bg = C.special, fg = C.background },
                        BlinkCmpKindNumber = {
                            bg = C.number,
                            fg = C.background,
                        },
                        BlinkCmpKindObject = {
                            bg = C.constant,
                            fg = C.background,
                        },
                        BlinkCmpKindOperator = {
                            bg = C.operator,
                            fg = C.background,
                        },
                        BlinkCmpKindPackage = {
                            bg = C.include,
                            fg = C.background,
                        },
                        BlinkCmpKindParameter = {
                            bg = C.identifier,
                            fg = C.background,
                        },
                        BlinkCmpKindProperty = {
                            bg = C.func,
                            fg = C.background,
                        },
                        BlinkCmpKindReference = {
                            bg = C.tag,
                            fg = C.background,
                        },
                        BlinkCmpKindSnippet = {
                            bg = C.include,
                            fg = C.background,
                        },
                        BlinkCmpKindStaticMethod = {
                            bg = C.func,
                            fg = C.background,
                        },
                        BlinkCmpKindString = {
                            bg = C.string,
                            fg = C.background,
                        },
                        BlinkCmpKindStruct = { bg = C.type, fg = C.background },
                        BlinkCmpKindText = {
                            bg = C.foreground,
                            fg = C.background,
                        },
                        BlinkCmpKindTypeAlias = {
                            bg = C.typedef,
                            fg = C.background,
                        },
                        BlinkCmpKindType = { bg = C.type, fg = C.background },
                        BlinkCmpKindTypeParameter = {
                            bg = C.type,
                            fg = C.background,
                        },
                        BlinkCmpKindUnit = { bg = C.type, fg = C.background },
                        BlinkCmpKindValue = { bg = C.string, fg = C.background },
                        BlinkCmpKindVariable = {
                            bg = C.variable,
                            fg = C.background,
                        },
                        BlinkCmpKindRipgrepRipgrep = {
                            bg = U.blend(C.color1, C.color3, 0.5),
                            fg = C.background,
                        },
                    }
                end,
            },
        },
    },
}
