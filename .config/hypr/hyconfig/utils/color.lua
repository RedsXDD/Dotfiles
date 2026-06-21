local M = {}
M.dim_strength = 0.5

local function ensureColor(color)
    local result = color

    -- Ensure the blended value is not less than 0.
    -- This prevents the color from being too dark.
    result = math.max(0, result)

    -- Ensure the blended value is not more than 255.
    -- This prevents the color from being too bright.
    result = math.min(result, 255)

    -- Round the blended value to the nearest integer.
    -- This ensures the color value is a whole number.
    result = math.floor(result + 0.5)

    return result
end

function M.hexToRgb(hex_color)
    local hex_chars = "[abcdef0-9][abcdef0-9]"
    local pattern = "^#("
        .. hex_chars
        .. ")("
        .. hex_chars
        .. ")("
        .. hex_chars
        .. ")$"
    hex_color = string.lower(hex_color)

    assert(
        string.find(hex_color, pattern) ~= nil,
        "hex_to_rgb: invalid hex_str: " .. tostring(hex_color)
    )

    local r, g, b = string.match(hex_color, pattern)
    return {
        tonumber(r, 16),
        tonumber(g, 16),
        tonumber(b, 16),
    }
end

function M.blend(color1, color2, percentage)
    -- Convert factor to a number if it's a hex string. Making sure it's betwheen 0 and 1.
    percentage = type(percentage) == "string"
            and math.abs((tonumber(percentage, 16) / 0xff))
        or math.abs(percentage)

    -- Convert hex colors to RGB.
    local rgb_color1 = M.hexToRgb(color1)
    local rgb_color2 = M.hexToRgb(color2)

    -- Function to blend a single color channel.
    local blendChannel = function(i)
        local result = (
            percentage * rgb_color1[i] + ((1 - percentage) * rgb_color2[i])
        )
        return ensureColor(result)
    end

    -- Convert the blended RGB color back to hexadecimal and return it.
    return string.format(
        "#%02x%02x%02x",
        blendChannel(1),
        blendChannel(2),
        blendChannel(3)
    )
end

function M.darken(color, factor)
    factor = math.abs(factor)
    local rgb_color = M.hexToRgb(color)

    -- Function to subtract the factor from each component of the RGB color.
    local blendChannel = function(index)
        local blend = (rgb_color[index] - factor)
        return ensureColor(blend)
    end

    -- Convert the darkened RGB color back to hexadecimal and return it.
    return string.format(
        "#%02x%02x%02x",
        blendChannel(1),
        blendChannel(2),
        blendChannel(3)
    )
end

function M.lighten(color, factor)
    factor = math.abs(factor)
    local rgb_color = M.hexToRgb(color)

    -- Function to add the factor from each component of the RGB color.
    local blendChannel = function(index)
        local blend = (rgb_color[index] + factor)
        return ensureColor(blend)
    end

    -- Convert the lightened RGB color back to hexadecimal and return it.
    return string.format(
        "#%02x%02x%02x",
        blendChannel(1),
        blendChannel(2),
        blendChannel(3)
    )
end

local function saturate(color, percentage)
    local rgb = M.hexToRgb(color)

    table.sort(rgb)
    local rgb_intensity = {
        min = rgb[1] / 255,
        mid = rgb[2] / 255,
        max = rgb[3] / 255,
    }

    -- All colors have same intensity, which means the
    -- original color is gray, so we can't change saturation.
    if rgb_intensity.max == rgb_intensity.min then return color end

    local new_intensities = {}
    new_intensities.max = rgb_intensity.max
    new_intensities.min = rgb_intensity.max * (1 - percentage)

    if rgb_intensity.mid == rgb_intensity.min then
        new_intensities.mid = new_intensities.min
    else
        local intensity_proportion = (rgb_intensity.max - rgb_intensity.mid)
            / (rgb_intensity.mid - rgb_intensity.min)
        new_intensities.mid = (
            intensity_proportion * new_intensities.min + rgb_intensity.max
        ) / (intensity_proportion + 1)
    end

    for i, v in pairs(new_intensities) do
        new_intensities[i] = math.floor(v * 255)
    end

    table.sort(new_intensities)
    return (
        M.RgbToHex({
            new_intensities.max,
            new_intensities.min,
            new_intensities.mid,
        })
    )
end

local function desaturate(color, percentage)
    local rgb = M.hexToRgb(color)
    local r, g, b = rgb[1], rgb[2], rgb[3]

    local gray = (r + g + b) / 3
    local ret_r = r + (gray - r) * percentage
    local ret_g = g + (gray - g) * percentage
    local ret_b = b + (gray - b) * percentage

    ret_r = math.floor(math.min(math.max(ret_r, 0), 255) + 0.5)
    ret_g = math.floor(math.min(math.max(ret_g, 0), 255) + 0.5)
    ret_b = math.floor(math.min(math.max(ret_b, 0), 255) + 0.5)

    return M.RgbToHex({ ret_r, ret_g, ret_b })
end

function M.saturate(color, percentage)
    return percentage > 0 and saturate(color, percentage)
        or desaturate(color, math.abs(percentage))
end

-- Import wallust colorscheme from ~/.cache/wallust/colors.lua template.
local xdg_cache_dir = "" .. os.getenv("XDG_CACHE_HOME")
    or os.getenv("HOME") .. "/.cache"
local has_C, --[[@type boolean]]
    C --[[@class WallustPalette]] =
    pcall(dofile, xdg_cache_dir .. "/wallust/colors.lua")
assert(has_C, "Couldn't load wallust's colorscheme file.")

--[[
--  PERF: Setup C.dim_bg according to dim_strength.
--  HACK:
--  I have no idea why,
--  but apparently dividing by 3 makes the color match
--  hyprlands "dimmed bg color" almost perfectly.
--]]
C.dim_bg = not M.dim_strength and C.background
    or M.darken(C.background, (M.dim_strength * 100) / 3)
M.palette = C

return M
