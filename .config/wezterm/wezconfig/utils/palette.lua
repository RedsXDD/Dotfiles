local M = {}
local U = require("wezconfig.utils.color")
M.have_dim_bg = true

-- Import wallust colorscheme from ~/.cache/wallust/colors.lua template.
local xdg_cache_dir = "" .. os.getenv("XDG_CACHE_HOME")
    or os.getenv("HOME") .. "/.cache"
local has_C, --[[@type boolean]]
    C --[[@class WallustPalette]] =
    pcall(dofile, xdg_cache_dir .. "/wallust/colors.lua")
assert(has_C, "Couldn't load wallust's colorscheme file.")

C.dim_bg = M.have_dim_bg and U.darken(C.background, 5) or C.background
C.lualine_b = U.blend(C.color8, C.background, 0.5)
C.lualine_c = U.blend(C.color8, C.background, 0.3)

function M.get() return C end

return M
