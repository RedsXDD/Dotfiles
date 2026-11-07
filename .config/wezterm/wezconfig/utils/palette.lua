local C = nil --[[@class WallustPalette]]
local U = require("wezconfig.utils.color")
local Tbl = require("wezconfig.utils.tbl")

local M = {
    did_setup = false,
    options = nil,
    default_options = {
        dim_bg = false,
    },
}

---@param config? Wezconfig.utils.palette.options
function M.setup(config)
    config = config or {}
    M.options = Tbl.deep_extend("keep", config, M.default_options)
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

    if not C.color16 then C.color16 = U.blend(C.color1, C.color3, 0.5) end
    C.dim_bg = M.options.dim_bg and U.darken(C.background, 5) or C.background
    C.lualine_b = U.blend(C.color8, C.background, 0.5)
    C.lualine_c = U.blend(C.color8, C.background, 0.3)

    return C
end

setmetatable(M, {
    __index = function(_, k)
        if k == "options" then return M.defaults end
    end,
})

return M
