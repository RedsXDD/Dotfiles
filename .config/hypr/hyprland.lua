-- ---------------------------------------------------------------- --

-- ██╗  ██╗██╗   ██╗██████╗ ██████╗ ██╗      █████╗ ███╗   ██╗██████╗
-- ██║  ██║╚██╗ ██╔╝██╔══██╗██╔══██╗██║     ██╔══██╗████╗  ██║██╔══██╗
-- ███████║ ╚████╔╝ ██████╔╝██████╔╝██║     ███████║██╔██╗ ██║██║  ██║
-- ██╔══██║  ╚██╔╝  ██╔═══╝ ██╔══██╗██║     ██╔══██║██║╚██╗██║██║  ██║
-- ██║  ██║   ██║   ██║     ██║  ██║███████╗██║  ██║██║ ╚████║██████╔╝
-- ╚═╝  ╚═╝   ╚═╝   ╚═╝     ╚═╝  ╚═╝╚══════╝╚═╝  ╚═╝╚═╝  ╚═══╝╚═════╝

-- ---------------------------------------------------------------- --

--[[
--  HACK:
--  At the very minimum we should configure the monitor before anything else.
--  That's because, if we update the config, and we break something, we at the
--  very least will have a working monitor to properly see what's going on.
--]]
hl.monitor({
    output = "",
    mode = "preferred",
    position = "auto",
    scale = 0.8,
    bitdepth = 8,
})

-- NOTE: Keyboard also important.
hl.config({
    input = {
        kb_layout = "br",
        kb_variant = "nodeadkeys",
        kb_model = "pc105",
        kb_options = "grp:alt_space_toggle",
        kb_rules = "",
        follow_mouse = 1,
        sensitivity = 0, -- -1.0 - 1.0, 0 means no modification.
        touchpad = {
            natural_scroll = false,
        },
    },
})

-- PERF: Recursively load all configuration files.
local xdg_config_dir = "" .. os.getenv("XDG_CONFIG_HOME")
    or os.getenv("HOME") .. "/.config"
local hypr_configdir = xdg_config_dir .. "/hypr/hyconfig"

local files = io.popen(
    string.format(
        "find -L '%s' -maxdepth 1 -name '*.lua' -type f -exec basename {} .lua \\; | sort",
        hypr_configdir
    )
)

assert(files, "Couldn't find hyprland's configuration files!")
for path in files:lines() do
    local ok, err
    if path == "init" then
        ok, err = pcall(require, "hyconfig")
    else
        ok, err = pcall(require, "hyconfig." .. path)
    end

    if not ok then
        hl.notification.create({
            text = "Hyprland: " .. path .. "\n" .. tostring(err),
            icon = "warning",
            timeout = 8000,
        })
    end
end

files:close()
