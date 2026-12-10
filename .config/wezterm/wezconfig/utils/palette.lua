local M = {}
local U = require("wezconfig.utils.color")

local C = nil --[[@class WallustPalette]]
function M.get()
    if C then return C end

    -- Import wallust colorscheme from ~/.cache/wallust/colors.lua template.
    local has_C = nil
    local xdg_cache_dir = "" .. os.getenv("XDG_CACHE_HOME")
        or os.getenv("HOME") .. "/.cache"

    has_C, C = pcall(dofile, xdg_cache_dir .. "/wallust/colors.lua")
    assert(has_C, "Couldn't load wallust's colorscheme file.")

    if not C.color16 then C.color16 = U.blend(C.color1, C.color3, 0.5) end
    C.dim_bg = Wezconfig.dim_bg and U.darken(C.background, 5) or C.background
    C.lualine_b = U.blend(C.color8, C.background, 0.5)
    C.lualine_c = U.blend(C.color8, C.background, 0.3)

    return C
end

return M
