--!strict
-- Pure numeric/string helpers. No Roblox API: safe under the `luau` CLI.

local Util = {}

-- Formats an integer with thousands separators (e.g. 1240 -> "1,240").
function Util.formatNumber(value: number): string
    local text = tostring(math.floor(value))
    local grouped = text:reverse():gsub("(%d%d%d)", "%1,")
    local result = grouped:reverse()
    if result:sub(1, 1) == "," then
        result = result:sub(2)
    end
    return result
end

function Util.clamp(value: number, minimum: number, maximum: number): number
    if value < minimum then
        return minimum
    end
    if value > maximum then
        return maximum
    end
    return value
end

function Util.lerp(a: number, b: number, alpha: number): number
    return a + (b - a) * Util.clamp(alpha, 0, 1)
end

return Util
