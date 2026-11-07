---@return Hyconfig.keybinds.resize_submaps.ret
---@param key string
---@param gaps_opt string
---@param increment_step number
---@diagnostic disable-next-line: unused-local, unused-function
local function setmap(key, gaps_opt, increment_step)
    assert(
        gaps_opt == "gaps_in" or gaps_opt == "gaps_out",
        "Invalid gaps configuration option for setmap."
    )

    ---@type Hyconfig.keybinds.resize_submaps.ret
    return {
        "" .. key,
        opts = { repeating = true },
        function()
            local gaps = hl.get_config(string.format("general.%s", gaps_opt))

            for direction, current_value in pairs(gaps) do
                gaps[direction] = current_value + increment_step
            end

            hl.config({
                general = {
                    ["" .. gaps_opt] = gaps,
                },
            })
        end,
    }
end

--[[ Resize inner gaps with <Mod + G> + { h, l }. ]]
--[[ Resize outer gaps with <Mod + G> + { j, k }. ]]
return {
    ["resize gaps"] = {
        { Modkeys.super, Modkeys.shift, "G" },
        submaps = {
            setmap("H", "gaps_in", 5),
            setmap("J", "gaps_out", 5),
            setmap("K", "gaps_out", -5),
            setmap("L", "gaps_in", -5),
        },
    },
}
