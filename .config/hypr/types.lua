---@class WallustPalette
---@field background string
---@field foreground string
---@field cursor string
---@field color0 string
---@field color1 string
---@field color2 string
---@field color3 string
---@field color4 string
---@field color5 string
---@field color6 string
---@field color7 string
---@field color8 string
---@field color9 string
---@field color10 string
---@field color11 string
---@field color12 string
---@field color13 string
---@field color14 string
---@field color15 string
---@field color16 string
---@field dim_bg_inactive string
---@field visual string

---@class Hyconfig.utils.keybinds.layout_bind.bind_table
---@field dwindle? function | HL.Dispatcher
---@field master? function | HL.Dispatcher
---@field monocle? function | HL.Dispatcher
---@field scrolling? function | HL.Dispatcher

---@class Hyconfig.utils.keybind.set_keybind.config
---@field bind string
---@field dispatch string | HL.Dispatcher
---@field opts table | nil

---@class Hyconfig.utils.keybind.set_submap.config
---@field name string
---@field activation_bind string
---@field submaps table<table[]>

---@alias Hyconfig.utils.notify.notify_send_urgencies
---| "low"
---| "normal"
---| "critical"

---@alias Hyconfig.hyprctl_urgencies
---| "warning"
---| "info"
---| "hint"
---| "error"
---| "confused"
---| "ok"

---@class Hyconfig.utils.notify.config
---@field msg? string
---@field app_name? string
---@field font_size? number
---@field hint? string
---@field icon? string
---@field replace_id? number
---@field timeout? number
---@field title? string
---@field use_hlnotify? boolean
---@field urgency? Hyconfig.utils.notify.notify_send_urgencies|Hyconfig.hyprctl_urgencies

---@class Hyconfig.utils.palette.options
---@field dim_bg? boolean
---@field dim_strength? number

---@field terminals string[]
---@field workspaces table<string, string[]>
---@field opacity Hyconfig.winrules.opacity
---@field tbl_to_winclass fun(tbl: string[]): string

---@class Hyconfig.winrules.opacity
---@field level number
---@field windows string[]
