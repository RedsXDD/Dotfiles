---@class Hyconfig.keybinds.resize_submaps.ret
---@field [1] string
---@field [2] fun()
---@field opts HL.BindOptions

---@return Hyconfig.keybinds.resize_submaps.ret
---@param key string
---@param x_step number
---@param y_step number
local function setmap(key, x_step, y_step)
    ---@type Hyconfig.keybinds.resize_submaps.ret
    return {
        "" .. key,
        function()
            hl.dispatch(hl.dsp.window.resize({
                x = x_step,
                y = y_step,
                relative = true,
            }))
        end,
        opts = { repeating = true },
    }
end

--[[ Resize active window by using <Mod + R> + { h, j, k, l }. ]]
local resize_step = 50
return {
    resize = {
        { Modkeys.super, "R" },
        submaps = {
            setmap("H", -resize_step, 0),
            setmap("J", 0, resize_step),
            setmap("K", 0, -resize_step),
            setmap("L", resize_step, 0),
        },
    },
}
