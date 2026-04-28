local M = {}

---@return table
---@param has_display boolean
function M.get(has_display)
    local ret = has_display
            and {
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
                sessions = "󰍹 ",
            }
        or {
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
            sessions = "S ",
        }

    ret.header = {
        [[ ██████   █████                   █████   █████  ███                 ]],
        [[░░██████ ░░███                   ░░███   ░░███  ░░░                  ]],
        [[ ░███░███ ░███   ██████   ██████  ░███    ░███  ████  █████████████  ]],
        [[ ░███░░███░███  ███░░███ ███░░███ ░███    ░███ ░░███ ░░███░░███░░███ ]],
        [[ ░███ ░░██████ ░███████ ░███ ░███ ░░███   ███   ░███  ░███ ░███ ░███ ]],
        [[ ░███  ░░█████ ░███░░░  ░███ ░███  ░░░█████░    ░███  ░███ ░███ ░███ ]],
        [[ █████  ░░█████░░██████ ░░██████     ░░███      █████ █████░███ █████]],
        [[░░░░░    ░░░░░  ░░░░░░   ░░░░░░       ░░░      ░░░░░ ░░░░░ ░░░ ░░░░░ ]],
        [[]],
        [[                  TIP: To exit, just $ sudo rm -rf /*                ]],
    }

    -- ret.header = {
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

    return ret
end

return M
