local U = require("utils.color")
local C = require("utils.palette").get()
local set = require("utils.style").set_style

---@param color string<WallustPalette>
---@return string
local function paw_setmode_color(color)
    return set({
        bold = true,
        back = not U.is_tty and color or C.color8,
        fore = not U.is_tty and C.statusline or color,
    })
end

require("plugins/vis-paw").setup({
    style_normal = paw_setmode_color(C.color4),
    style_visual = paw_setmode_color(C.color5),
    style_insert = paw_setmode_color(C.color6),
    style_replace = paw_setmode_color(C.color3),
    separator_left = " ",
    separator_right = " | ",
})
