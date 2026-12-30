local C = nil --[[@class WallustPalette]]
local U = require("hyconfig.utils.color")
local vim = require("hyconfig.utils.vim")

local M = {
    did_setup = false,
    default_options = {
        dim_bg = true, -- TODO: Setup to 'true' automatically when wezterm is transparent
        dim_strength = 0.5, -- TODO: add M.setup() on utils.color so this can be setup here and there from init.lua.
    },
}

---@param config? Hyconfig.utils.palette.options
function M.setup(config)
    config = config or {}
    M.options = vim.tbl_deep_extend("keep", config, M.default_options)
    M.did_setup = true
end

function M.get()
    if not M.did_setup then M.setup() end
    if C then return C end

    -- Import wallust colorscheme from ~/.cache/wallust/colors.lua template.
    local has_C = nil
    local xdg_cache_dir = "" .. os.getenv("XDG_CACHE_HOME")
        or os.getenv("HOME") .. "/.cache"

    has_C, C = pcall(dofile, xdg_cache_dir .. "/wallust/colors.lua")
    assert(has_C, "Couldn't load wallust's colorscheme file.")

    --[[
    --  PERF: Setup C.color16 if non-existent on wallust template.
    --  PERF: Setup C.dim_bg_inactive according to dim_strength.
    --  HACK:
    --  I have no idea why,
    --  but apparently dividing by 3 makes the color match
    --  hyprlands "dimmed bg color" almost perfectly.
    --]]
    if not C.color16 then C.color16 = U.blend(C.color1, C.color3, 0.5) end
    C.dim_bg_active = M.options.dim_bg and U.darken(C.background, 5)
        or C.background
    C.dim_bg_inactive = not M.options.dim_strength and C.background
        or U.darken(C.background, (M.options.dim_strength * 100) / 3)

    return C
end

setmetatable(M, {
    __index = function(_, k)
        if k == "options" then return M.default_options end
    end,
})

return M
