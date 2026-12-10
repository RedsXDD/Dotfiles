local M = {}
local wezterm = require("wezterm")

function M.setup(config)
    config = config or {}
    config.hyperlink_rules = wezterm.default_hyperlink_rules
            and wezterm.default_hyperlink_rules()
        or {}

    -- GitHub/GitLab user/project paths.
    table.insert(config.hyperlink_rules, {
        regex = [[["]?([\w\d]{1}[-\w\d]+)(/){1}([-\w\d\.]+)["]?]],
        format = "https://www.github.com/$1/$3",
    })

    -- Absolute UNIX paths with optional :line[:col].
    table.insert(config.hyperlink_rules, {
        regex = [[(/[^:\s'")]+):(\d+):?(\d+)?]],
        format = "file://$1:$2:$3",
    })

    -- Home-relative paths (~) with optional :line[:col].
    table.insert(config.hyperlink_rules, {
        regex = [[(~[^:\s'")]+):(\d+):?(\d+)?]],
        format = "file://$1:$2:$3",
    })

    -- Relative paths with :line[:col] (compiler/linter output).
    table.insert(config.hyperlink_rules, {
        regex = [[([\w\d._/-]+\.\w+):(\d+):?(\d+)?]],
        format = "file://$1:$2:$3",
    })

    -- Robust file:// URI matcher.
    table.insert(config.hyperlink_rules, {
        regex = [[(file://[^]\s'")]+)]],
        format = "$1",
    })
end

return M
