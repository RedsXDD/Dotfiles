local wezterm = require("wezterm") ---@type Wezterm
local tabline =
    wezterm.plugin.require("https://github.com/michaelbrusegard/tabline.wez") ---@type TablineWez

local M = {}
local I = wezterm.nerdfonts
local U = require("wezconfig.utils.color")
local C = require("wezconfig.utils.palette").get()

local grab = {}
---@param mode string
function grab.icon(mode) return M.icons_enabled and M:_grab(mode)[1] or "" end
---@param mode string
function grab.color(mode) return M:_grab(mode)[2] end
M = {
    icons_enabled = true,
    autohide_mode = false,
    modules = {
        battery = true,
        cpu = false,
        ram = false,
        datetime = true,
        workspace = true,
        domain = true,
    },
    config_overrides = {
        enable_tab_bar = true,
        hide_tab_bar_if_only_one_tab = true,
        show_new_tab_button_in_tab_bar = true,
        tab_and_split_indices_are_zero_based = false,
        tab_bar_at_bottom = false,
        use_fancy_tab_bar = false,
        window_decorations = "NONE",
        window_padding = {
            left = 10,
            bottom = 0,
            top = 0,
            right = 10,
        },
    },
    icons = {
        normal_mode = { I.md_diamond, C.color4 },
        leader_mode = { I.dev_terminal, C.color1 },
        search_mode = { I.oct_search, C.color2 },
        copy_mode = { I.md_content_copy, C.color3 },
        resize_mode = { I.md_arrow_expand_all, C.color5 },
        ressurect_mode = { I.md_backup_restore, C.color16 },
        zoom = { I.oct_zoom_in, C.color2 },
        cpu = { I.oct_cpu, U.blend(C.background, C.foreground, 0.5) },
        ram = { I.cod_server, C.foreground },
        workspace = { I.fa_window_maximize, C.color6 },
        battery = {
            empty = { I.fa_battery_empty, C.color1 },
            quarter = { I.fa_battery_quarter, C.color16 },
            half = { I.fa_battery_half, C.color3 },
            three_quarters = { I.fa_battery_three_quarters, C.color6 },
            full = { I.fa_battery_full, C.color2 },
        },
        domain = {
            default = { I.md_monitor, C.foreground },
            ssh = { I.md_ssh, C.color3 },
            wsl = { I.md_microsoft_windows, C.color4 },
            docker = { I.md_docker, C.color6 },
            unix = { I.cod_terminal_linux, C.color2 },
        },
        datetime = {
            ["00"] = { I.md_clock_time_twelve, C.color5 },
            ["01"] = { I.md_clock_time_one, C.color5 },
            ["02"] = { I.md_clock_time_two, C.color5 },
            ["03"] = { I.md_clock_time_three, C.color5 },
            ["04"] = { I.md_clock_time_four, C.color5 },
            ["05"] = { I.md_clock_time_five, C.color5 },
            ["07"] = { I.md_clock_time_seven, C.color5 },
            ["08"] = { I.md_clock_time_eight, C.color5 },
            ["09"] = { I.md_clock_time_nine, C.color5 },
            ["10"] = { I.md_clock_time_ten, C.color5 },
            ["11"] = { I.md_clock_time_eleven, C.color5 },
            ["12"] = { I.md_clock_time_twelve, C.color5 },
            ["13"] = { I.md_clock_time_one, C.color5 },
            ["14"] = { I.md_clock_time_two, C.color5 },
            ["15"] = { I.md_clock_time_three, C.color5 },
            ["16"] = { I.md_clock_time_four, C.color5 },
            ["17"] = { I.md_clock_time_five, C.color5 },
            ["18"] = { I.md_clock_time_six, C.color5 },
            ["19"] = { I.md_clock_time_seven, C.color5 },
            ["20"] = { I.md_clock_time_eight, C.color5 },
            ["21"] = { I.md_clock_time_nine, C.color5 },
            ["22"] = { I.md_clock_time_ten, C.color5 },
            ["23"] = { I.md_clock_time_eleven, C.color5 },
        },
    },
}

-- Ref: https://github.com/michaelbrusegard/tabline.wez/issues/102#issuecomment-4063462724
local mode_module = require("tabline.components.window.mode")
if not mode_module._leader_override_applied then --only init once
    local original_get = mode_module.get
    mode_module.get = function(window)
        if window:leader_is_active() then
            return "leader_mode"
        else
            return original_get(window)
        end
    end
    mode_module._leader_override_applied = true
end

---@param window Window
local function enabled_on_leader(window)
    if not M.autohide_mode then return true end
    return window
        and (window:leader_is_active() or window:active_key_table() ~= nil)
end

local function hour_to_icon()
    local ret = {}
    for hour, _ in pairs(M.icons.datetime) do
        ret[hour] = {
            grab.icon("datetime." .. hour),
            color = { fg = grab.color("datetime." .. hour) },
        }
    end
    return ret
end

local function battery_to_icon()
    local ret = {}
    for battery_lvl, _ in pairs(M.icons.battery) do
        ret[battery_lvl] = {
            grab.icon("battery." .. battery_lvl),
            color = { fg = grab.color("battery." .. battery_lvl) },
        }
    end
    return ret
end

local function domain_to_icon()
    local ret = {}
    for domain_type, _ in pairs(M.icons.domain) do
        ret[domain_type] = {
            grab.icon("domain." .. domain_type),
            color = { fg = grab.color("domain." .. domain_type) },
        }
    end
    return ret
end

---@param str string
---@param window Window
local function mode_to_icon(str, window)
    if window:leader_is_active() then
        return grab.icon("leader_mode") .. " " .. "LEADER"
    end

    local current_mode = window:active_key_table()
        or "normal_mode"
        or grab.icon("normal_mode")
    local icon = M.icons[current_mode] and grab.icon(current_mode)

    if icon ~= "" then icon = icon .. " " end
    return icon
        .. (current_mode and current_mode:upper():gsub("_.*", "") or str)
end

---@param config Config
function M.setup(config)
    if not package.loaded["wezconfig.theme"] then
        require("wezconfig.theme").setup(config)
    end

    local zero_based = config.tab_and_split_indices_are_zero_based
    local tabline_opts = {
        options = {
            icons_enabled = M.icons_enabled,
            tabs_enabled = true,
            component_separators = "",
            tab_separators = "",
            section_separators = "",
            theme = config.colors or {},
            theme_overrides = {
                normal_mode = {
                    a = { bg = grab.color("normal_mode") },
                    b = { bg = C.lualine_c, fg = grab.color("normal_mode") },
                    c = { bg = C.background, fg = C.foreground },
                },
                copy_mode = {
                    a = { bg = grab.color("copy_mode") },
                    b = { bg = C.lualine_c, fg = grab.color("copy_mode") },
                    c = { bg = C.background, fg = C.foreground },
                },
                search_mode = {
                    a = { bg = grab.color("search_mode") },
                    b = { bg = C.lualine_c, fg = grab.color("search_mode") },
                    c = { bg = C.background, fg = C.foreground },
                },
                leader_mode = {
                    a = { bg = grab.color("leader_mode"), fg = C.background },
                    b = { bg = C.lualine_c, fg = grab.color("leader_mode") },
                    c = { bg = C.background, fg = C.foreground },
                },
                resize_mode = {
                    a = { bg = grab.color("resize_mode"), fg = C.background },
                    b = { bg = C.lualine_c, fg = grab.color("resize_mode") },
                    c = { bg = C.background, fg = C.foreground },
                },
                ressurect_mode = {
                    a = { bg = grab.color("ressurect_mode"), fg = C.background },
                    b = { bg = C.lualine_c, fg = grab.color("ressurect_mode") },
                    c = { bg = C.background, fg = C.foreground },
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
            tabline_y = {},
            tabline_z = {
                { "mode", cond = enabled_on_leader, fmt = mode_to_icon },
            },
            tabline_x = {
                {
                    "datetime",
                    cond = function() return M.modules.datetime end,
                    padding = { left = 0, right = 1 },
                    hour_to_icon = hour_to_icon(),
                },
                {
                    "battery",
                    padding = { left = 0, right = 1 },
                    cond = function() return M.modules.battery end,
                    battery_to_icon = battery_to_icon(),
                },
                {
                    "cpu",
                    cond = function() return M.modules.cpu end,
                    padding = { left = 0, right = 1 },
                    icon = {
                        grab.icon("cpu"),
                        color = { fg = grab.color("cpu") },
                    },
                },
                {
                    "ram",
                    cond = function() return M.modules.ram end,
                    padding = { left = 0, right = 1 },
                    fmt = function(str) return str:gsub(" ", "") end,
                    icon = {
                        grab.icon("ram"),
                        color = { fg = grab.color("ram") },
                    },
                },
                {
                    "workspace",
                    cond = function() return M.modules.workspace end,
                    padding = { left = 0, right = 1 },
                    icon = {
                        grab.icon("workspace"),
                        color = { fg = grab.color("workspace") },
                    },
                },
                {
                    "domain",
                    cond = function() return M.modules.domain end,
                    padding = { left = 0, right = 1 },
                    domain_to_icon = domain_to_icon(),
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
                    icon = {
                        grab.icon("zoom"),
                        color = { fg = grab.color("zoom") },
                    },
                },
            },
        },
    }

    tabline.setup(tabline_opts)
    tabline.apply_to_config(config)
    for override, value in pairs(M.config_overrides) do
        config[override] = value
    end
end

setmetatable(M, {
    __index = function(_, k)
        if k == "_grab" then
            return function(self, mode)
                local current = self.icons
                for part in string.gmatch(mode, "[^%.]+") do
                    current = current[part] --[[@as table]]
                    if current == nil then return nil end
                end
                return current
            end
        end
    end,
})

return M
