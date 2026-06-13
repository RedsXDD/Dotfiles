local M = {}
M.is_tty = vim.env.DISPLAY == nil
M.colorscheme = {
    main = "neopywal-dark",
    normal = "habamax",
    tty = "desert",
}
M.icons = {
    dap = not M.is_tty and {
        Debug = " ",
        LogPoint = "",
        Stopped = { "󰁕 ", "DiagnosticWarn", "DapStoppedLine" },
        Breakpoint = " ",
        BreakpointCondition = " ",
        BreakpointRejected = { " ", "DiagnosticError" },
    } or {
        Debug = "% ",
        LogPoint = ".>",
        Stopped = { "-", "DiagnosticWarn", "DapStoppedLine" },
        Breakpoint = "*",
        BreakpointCondition = "?",
        BreakpointRejected = { "!", "DiagnosticError" },
    },

    diagnostics = not M.is_tty and {
        Error = " ",
        Warn = " ",
        Hint = " ",
        Info = " ",
    } or {
        Error = "E",
        Warn = "W",
        Hint = "H",
        Info = "I",
    },

    fillchars = not M.is_tty and {
        foldopen = "",
        foldclose = "",
        fold = "·",
        foldsep = "│",
        diff = "╱",
        eob = "󰜥",
    } or {
        foldopen = "-",
        foldclose = ">",
        fold = "-",
        foldsep = "|",
        diff = "/",
        eob = "~",
        horiz = "-",
        horizup = "-",
        horizdown = "-",
        vert = "|",
        vertleft = "|",
        vertright = "|",
        verthoriz = "+",
    },

    git = not M.is_tty and {
        added = " ",
        modified = " ",
        removed = " ",
        add = "▎",
        change = "▎",
        delete = "",
        topdelete = "",
        changedelete = "",
        untracked = "▎",
    } or {
        added = "[+]",
        modified = "[~]",
        removed = "[-]",
        add = "+",
        change = "~",
        delete = "-",
        topdelete = "^",
        changedelete = "<",
        untracked = "?",
    },

    kinds = not M.is_tty and {
        Array = "  ",
        Boolean = " 󰨙 ",
        Class = "  ",
        Codeium = " 󰘦 ",
        Color = " 󰏘 ",
        Control = "  ",
        Collapsed = "  ",
        Constant = " 󰏿 ",
        Constructor = "  ",
        Copilot = "  ",
        Enum = "  ",
        EnumMember = "  ",
        Event = "  ",
        Field = "  ",
        File = " 󰈙 ",
        Function = " 󰊕 ",
        Interface = "  ",
        Key = "  ",
        Keyword = " 󰌋 ",
        Method = " 󰊕 ",
        Module = "  ",
        Namespace = " 󰦮 ",
        Null = "  ",
        Number = " 󰎠 ",
        Object = "  ",
        Operator = "  ",
        Package = "  ",
        Property = " 󰜢 ",
        Reference = "  ",
        Snippet = "  ",
        String = "  ",
        Struct = " 󰆼 ",
        Supermaven = "  ",
        TabNine = " 󰏚 ",
        Text = "  ",
        TypeParameter = "  ",
        Unit = " 󰑭 ",
        Value = "  ",
        Variable = " 󰀫 ",
    } or {
        Array = " [] ",
        Boolean = " 0/1 ",
        Class = " #=# ",
        Codeium = " {.} ",
        Color = " (*) ",
        Control = " %-% ",
        Collapsed = " <<< ",
        Constant = " Phi ",
        Constructor = " [?] ",
        Copilot = " GHC ",
        Enum = " A-Z ",
        EnumMember = " A-Z ",
        Event = " >>> ",
        Field = " [:] ",
        File = " [F] ",
        Function = " Fun ",
        Interface = " *-* ",
        Key = " Abc ",
        Keyword = " <*> ",
        Method = " FuM ",
        Module = " [#] ",
        Namespace = " ]-# ",
        Null = " (0) ",
        Number = " 123 ",
        Object = " { } ",
        Operator = " +/- ",
        Package = " [#] ",
        Property = " {+} ",
        Reference = " <-> ",
        Snippet = " < > ",
        String = " Abc ",
        Struct = " [=] ",
        Supermaven = " <S> ",
        TabNine = " Tb9 ",
        Text = " TxT ",
        TypeParameter = " <T> ",
        Unit = " 1-9 ",
        Value = " Abc ",
        Variable = " Var ",
    },

    lazy = not M.is_tty and {
        cmd = " ",
        config = "",
        event = " ",
        favorite = " ",
        ft = " ",
        init = " ",
        import = " ",
        keys = " ",
        lazy = "󰒲 ",
        -- loaded = "●",
        -- not_loaded = "○",
        loaded = "",
        not_loaded = "",
        plugin = " ",
        runtime = " ",
        require = "󰢱 ",
        source = " ",
        start = " ",
        task = "✔ ",
        list = {
            "●",
            "➜",
            "★",
            "‒",
        },
    } or {
        cmd = "[:]",
        config = "[?]",
        event = "[$]",
        favorite = "[*]",
        ft = "[FT]",
        init = "[^]",
        import = "[<]",
        keys = "[K]",
        lazy = "zzz",
        loaded = "@",
        not_loaded = "O",
        plugin = "[]",
        runtime = "{}",
        require = "<=",
        source = "</>",
        start = "[>]",
        task = "^",
        list = {
            "@",
            ">",
            "*",
            "-",
        },
    },

    listchars = not M.is_tty and {
        tab = "» ",
        trail = "·",
        nbsp = "␣",
        extends = "▸",
        precedes = "◂",
    } or {
        tab = "- ",
        trail = ".",
        nbsp = "_",
        extends = ">",
        precedes = "<",
    },

    lualine = M.is_tty and {
        comp_separators = { left = "|", right = "|" },
        section_separators = {
            abc = { left = "", right = "" },
            xyz = { left = "", right = "" },
        },
    } or {
        comp_separators = {
            -- left = "",
            -- right = "",

            left = "|",
            right = "|",

            -- left = "",
            -- right = "",

            -- left = "",
            -- right = "",
            -- right = "",

            -- left = "",
            -- right = "",
        },
        section_separators = {
            abc = {
                -- left = "",
                -- right = "",

                -- left = "",
                -- right = "",

                -- left = "",
                -- right = "",
            },
            xyz = {
                -- left = "",
                -- right = "",

                -- left = "",
                -- right = "",

                -- left = "",
                -- left = "",
                -- right = "",
            },
        },
    },

    mason = not M.is_tty and {
        installed = "✓",
        pending = "➜",
        uninstalled = "✗",
    } or {
        installed = "*",
        pending = ">",
        uninstalled = "X",
    },

    misc = not M.is_tty and {
        computer = "  ",
        gh = " ",
        dots = "󰇘",
        indent = "│",
        indent_left = "└",
        file_explorer = "󰉋 ",
        directory_icon = "󰉋 ",
        float_border = "single",
    } or {
        computer = "",
        gh = "[GH] ",
        dots = "...",
        indent = "|",
        indent_left = "`-",
        file_explorer = "E ",
        directory_icon = "D ",
        float_border = { "+", "-", "+", "|", "+", "-", "+", "|" },
    },

    pick = not M.is_tty and {
        prompt_cursor = "▏",
        prompt_prefix = " ",
    } or {
        prompt_cursor = "_",
        prompt_prefix = "-> ",
    },

    snacks = not M.is_tty and {
        config_files = " ",
        corner_bottom = "└",
        corner_top = "┌",
        find_files = "󰱼 ",
        footer = "󱐋 ",
        indent_horizontal = "─",
        -- indent_vertical = "│", -- NOTE: get from misc.indent
        keymaps = " ",
        lazy_extras = " ",
        live_grep = "󰈬 ",
        mason = " ",
        new_file = " ",
        projects = "",
        quit = "󰅚 ",
        recent_files = "󰥔 ",
        recent_projects = " ",
        sessions = "󰍹 ",
    } or {
        config_files = "C ",
        corner_bottom = "+",
        corner_top = "+",
        find_files = "F ",
        footer = "=> ",
        indent_horizontal = "-",
        -- indent_vertical = "|",
        keymaps = "K ",
        lazy_extras = "* ",
        live_grep = "G ",
        mason = "M ",
        new_file = "N ",
        projects = "P ",
        quit = "Q ",
        recent_files = "R ",
        recent_projects = "P ",
        sessions = "S ",
    },

    telescope = not M.is_tty and {
        prompt_prefix = "  ",
        selection_caret = " ◆ ",
    } or {
        prompt_prefix = " > ",
        selection_caret = " * ",
    },

    which_key = not M.is_tty and {
        breadcrumb = "»",
        separator = "➜",
        ellipsis = "…",
    } or {
        breadcrumb = ">>",
        separator = ">",
        ellipsis = "...",
    },
}

M.icons.kinds.Folder = M.icons.misc.directory_icon
if M.is_tty then M.icons.kinds.Folder = M.icons.kinds.Folder:gsub(" ", "ir") end
M.icons.kinds.Folder = " " .. M.icons.kinds.Folder:gsub(" ", "") .. " "

M.icons.snacks.header = {
    [[ ██████   █████                   █████   █████  ███                 ]],
    [[░░██████ ░░███                   ░░███   ░░███  ░░░                  ]],
    [[ ░███░███ ░███   ██████   ██████  ░███    ░███  ████  █████████████  ]],
    [[ ░███░░███░███  ███░░███ ███░░███ ░███    ░███ ░░███ ░░███░░███░░███ ]],
    [[ ░███ ░░██████ ░███████ ░███ ░███ ░░███   ███   ░███  ░███ ░███ ░███ ]],
    [[ ░███  ░░█████ ░███░░░  ░███ ░███  ░░░█████░    ░███  ░███ ░███ ░███ ]],
    [[ █████  ░░█████░░██████ ░░██████     ░░███      █████ █████░███ █████]],
    [[░░░░░    ░░░░░  ░░░░░░   ░░░░░░       ░░░      ░░░░░ ░░░░░ ░░░ ░░░░░ ]],
    [[                                                                     ]],
    [[                  TIP: To exit, just $ sudo rm -rf /*                ]],
}

-- M.icons.snacks.header = {
--     [[                                                                   ]],
--     [[      ████ ██████           █████      ██                    ]],
--     [[     ███████████             █████                            ]],
--     [[     █████████ ███████████████████ ███   ███████████  ]],
--     [[    █████████  ███    █████████████ █████ ██████████████  ]],
--     [[   █████████ ██████████ █████████ █████ █████ ████ █████  ]],
--     [[ ███████████ ███    ███ █████████ █████ █████ ████ █████ ]],
--     [[██████  █████████████████████ ████ █████ █████ ████ ██████]],
--     [[]],
--     [[            TIP: To exit Neovim, just run $sudo rm -rf /*            ]],
-- }

---@param chdir boolean?
function M.toggle_mini_files(chdir)
    if not LazyVim.has("mini.files") then return end

    -- Prevent `require` from loading local files.
    local old_cwd = vim.uv.cwd()
    vim.fn.chdir("/tmp")
    local has_minifiles, files = pcall(require, "mini.files")
    if not has_minifiles then
        vim.notify("Mini.files could not be found.", vim.log.levels.ERROR)
        return
    end

    ---@diagnostic disable-next-line: param-type-mismatch
    vim.fn.chdir(old_cwd)

    local filepath = old_cwd
    if type(chdir) == "boolean" and chdir then
        filepath = vim.api.nvim_buf_get_name(0)
        filepath = filepath ~= "" and filepath or nil
    end

    if not files.close() then files.open(filepath, true) end
end

return M
