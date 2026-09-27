--!strict
-- Small shared helpers used by both realms.

local Util = {}

-- Returns a random point on the XZ plane inside a disc of the given radius.
function Util.randomPointInDisc(radius: number): Vector3
    local angle = math.random() * math.pi * 2
    local distance = math.sqrt(math.random()) * radius
    return Vector3.new(math.cos(angle) * distance, 0, math.sin(angle) * distance)
end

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

return Util
