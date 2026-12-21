--!strict
-- Compact number and timer formatting for GrowBrainrotEgg UI.

local NumberFormat = {}

local SUFFIXES = { "", "K", "M", "B", "T", "Qa", "Qi" }

function NumberFormat.compact(value: number?): string
    local n = tonumber(value) or 0
    local sign = if n < 0 then "-" else ""
    local abs = math.abs(n)
    if abs < 1000 then
        return sign .. tostring(math.floor(abs + 0.0001))
    end
    local tier = 1
    while abs >= 1000 and tier < #SUFFIXES do
        abs /= 1000
        tier += 1
    end
    local formatted = string.format("%.1f", abs):gsub("%.0$", "")
    return sign .. formatted .. SUFFIXES[tier]
end

function NumberFormat.timer(seconds: number?): string
    local sec = math.max(0, math.floor(tonumber(seconds) or 0))
    if sec >= 60 then
        return string.format("%02d:%02d", math.floor(sec / 60), sec % 60)
    end
    return tostring(sec) .. "s"
end

return NumberFormat
