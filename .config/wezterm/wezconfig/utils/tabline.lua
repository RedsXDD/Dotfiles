local wezterm = require("wezterm")
local palette = require("wezconfig.utils.palette")
local tabline =
    wezterm.plugin.require("https://github.com/michaelbrusegard/tabline.wez")

local C = palette.get()
local I = wezterm.nerdfonts
local U = require("wezconfig.utils.color")
local M = {
    autohide_mode = false,
    modules = {
        battery = true,
        cpu = false,
        ram = false,
        datetime = true,
        workspace = true,
        domain = true,
    },
    modes = {
        normal_mode = { I.md_diamond, C.color4 },
        leader_mode = { I.dev_terminal, C.color1 },
        search_mode = { I.oct_search, C.color2 },
        copy_mode = { I.md_content_copy, C.color3 },
        resize_pane = { I.md_arrow_expand_all, C.color5 },
        ressurect = { I.md_backup_restore, C.color16 },
    },
    colors = {
        zoom = C.color2,
        datetime = C.color5,
        cpu = U.blend(C.background, C.foreground, 0.5),
        ram = C.foreground,
        workspace = C.color6,
        battery = {
            empty = C.color1,
            quarter = C.color16,
            half = C.color3,
            three_quarters = C.color2,
            full = C.color2,
        },
    },
}

---@param window Window
local function enabled_on_leader(window)
    if not M.autohide_mode then return true end
    return window
        and (window:leader_is_active() or window:active_key_table() ~= nil)
end

---@param config Config
---@param mode_color string
local function tabline_config(config, mode_color)
    local zero_based = config.tab_and_split_indices_are_zero_based
    return {
        options = {
            icons_enabled = true,
            tabs_enabled = true,
            component_separators = "",
            tab_separators = "",
            section_separators = "",
            theme = config.colors or {},
            theme_overrides = {
                normal_mode = {
                    a = { bg = mode_color },
                    b = { bg = C.lualine_c, fg = mode_color },
                },
                copy_mode = {
                    a = { bg = M.modes.copy_mode[2] },
                    b = { bg = C.lualine_c, fg = M.modes.copy_mode[2] },
                },
                search_mode = {
                    a = { bg = M.modes.search_mode[2] },
                    b = { bg = C.lualine_c, fg = M.modes.search_mode[2] },
                },
                tab = {
                    active = { bg = C.lualine_c, fg = C.foreground },
                    inactive = { fg = C.color8 },
                    inactive_hover = { bg = C.dim_bg, fg = C.color5 },
                },
            },
        },
        sections = {
            extensions = {},
            tabline_a = {},
            tabline_b = {},
            tabline_c = {},
            tabline_x = {
                {
                    "datetime",
                    cond = function() return M.modules.datetime end,
                    padding = { left = 0, right = 1 },
                    hour_to_icon = (function()
                        local ret = {}
                        local datetime_icons = {
                            ["00"] = I.md_clock_time_twelve_outline,
                            ["01"] = I.md_clock_time_one_outline,
                            ["02"] = I.md_clock_time_two_outline,
                            ["03"] = I.md_clock_time_three_outline,
                            ["04"] = I.md_clock_time_four_outline,
                            ["05"] = I.md_clock_time_five_outline,
                            ["06"] = I.md_clock_time_six_outline,
                            ["07"] = I.md_clock_time_seven_outline,
                            ["08"] = I.md_clock_time_eight_outline,
                            ["09"] = I.md_clock_time_nine_outline,
                            ["10"] = I.md_clock_time_ten_outline,
                            ["11"] = I.md_clock_time_eleven_outline,
                            ["12"] = I.md_clock_time_twelve,
                            ["13"] = I.md_clock_time_one,
                            ["14"] = I.md_clock_time_two,
                            ["15"] = I.md_clock_time_three,
                            ["16"] = I.md_clock_time_four,
                            ["17"] = I.md_clock_time_five,
                            ["18"] = I.md_clock_time_six,
                            ["19"] = I.md_clock_time_seven,
                            ["20"] = I.md_clock_time_eight,
                            ["21"] = I.md_clock_time_nine,
                            ["22"] = I.md_clock_time_ten,
                            ["23"] = I.md_clock_time_eleven,
                        }
                        for hour, icon in pairs(datetime_icons) do
                            ret[hour] =
                                { icon, color = { fg = M.colors.datetime } }
                        end
                        return ret
                    end)(),
                },
                {
                    "battery",
                    padding = { left = 0, right = 1 },
                    cond = function() return M.modules.battery end,
                    battery_to_icon = (function()
                        local ret = {}
                        local battery_icons = {
                            empty = I.fa_battery_empty,
                            quarter = I.fa_battery_quarter,
                            half = I.fa_battery_half,
                            three_quarters = I.fa_battery_three_quarters,
                            full = I.fa_battery_full,
                        }
                        for battery_lvl, icon in pairs(battery_icons) do
                            ret[battery_lvl] = {
                                icon,
                                color = {
                                    fg = M.colors.battery[battery_lvl],
                                },
                            }
                        end
                        return ret
                    end)(),
                },
                {
                    "cpu",
                    cond = function() return M.modules.cpu end,
                    padding = { left = 0, right = 1 },
                    icon = { I.oct_cpu, color = { fg = M.colors.cpu } },
                },
                {
                    "ram",
                    cond = function() return M.modules.ram end,
                    padding = { left = 0, right = 1 },
                    fmt = function(str) return str:gsub(" ", "") end,
                    icon = { I.cod_server, color = { fg = M.colors.ram } },
                },
                {
                    "workspace",
                    cond = function() return M.modules.workspace end,
                    padding = { left = 0, right = 1 },
                    icon = {
                        I.cod_browser,
                        color = { fg = M.colors.workspace },
                    },
                },
                {
                    "domain",
                    cond = function() return M.modules.domain end,
                    padding = { left = 0, right = 1 },
                    domain_to_icon = (function()
                        local ret = {}
                        local domain_icons = {
                            default = I.md_monitor,
                            ssh = I.md_ssh,
                            wsl = I.md_microsoft_windows,
                            docker = I.md_docker,
                            unix = I.cod_terminal_linux,
                        }
                        for domain_type, icon in pairs(domain_icons) do
                            ret[domain_type] =
                                { icon, color = { fg = mode_color } }
                        end
                        return ret
                    end)(),
                },
            },
            tabline_y = {},
            tabline_z = {
                {
                    "mode",
                    cond = enabled_on_leader,
                    fmt = function(str, window)
                        local icon = ""
                        local current_mode = window:active_key_table()

                        if window:leader_is_active() then
                            current_mode = "LEADER"
                            icon = M.modes.leader_mode[1]
                        else
                            icon = M.modes[current_mode]
                                    and M.modes[current_mode][1]
                                or M.modes.normal_mode[1]
                        end

                        str = current_mode
                                and current_mode:upper():gsub("_.*", "")
                            or str

                        if icon ~= "" then icon = icon .. " " end
                        return icon .. str
                    end,
                },
            },
            tab_active = {
                { "index", zero_indexed = zero_based },
                {
                    "process",
                    icons_only = true,
                    padding = 0,
                    cond = function(tab) return tab.tab_title == "" end,
                },
                {
                    "parent",
                    padding = 0,
                    cond = function(tab) return tab.tab_title == "" end,
                    fmt = function(str) return str .. "/" end,
                },
                {
                    "cwd",
                    cond = function(tab) return tab.tab_title == "" end,
                    padding = { left = 0, right = 1 },
                },
                {
                    "tab",
                    cond = function(tab) return tab.tab_title ~= "" end,
                    padding = { left = 0, right = 1 },
                },
                {
                    "zoomed",
                    padding = { left = 0, right = 1 },
                    icon = { I.oct_zoom_in, color = { fg = M.colors.zoom } },
                },
            },
            tab_inactive = {
                { "index", zero_indexed = zero_based },
                {
                    "process",
                    icons_only = true,
                    padding = { left = 0, right = 1 },
                },
            },
        },
    }
end

---@param config Config
function M.setup(config)
    if not package.loaded["wezconfig.theme"] then
        require("wezconfig.theme").setup(config)
    end

    tabline.setup(tabline_config(config, M.modes.normal_mode[2]))
    wezterm.on("update-status", function(window)
        local mode_color = ""
        local current_mode = window:active_key_table()
        if current_mode then
            mode_color = M.modes[current_mode] and M.modes[current_mode][2]
                or M.modes.normal_mode[2]
        elseif window:leader_is_active() then
            mode_color = M.modes.leader_mode[2]
        else
            mode_color = M.modes.normal_mode[2]
        end
        tabline.setup(tabline_config(config, mode_color))
    end)

    tabline.apply_to_config(config)
end

return M
