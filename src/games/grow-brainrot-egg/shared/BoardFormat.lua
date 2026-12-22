--!strict
-- Pure number and duration formatters for plaza leaderboards.

local BoardFormat = {}

local SUFFIXES = { "", "K", "M", "B", "T", "Qa" }

function BoardFormat.number(value: number): string
    local n = math.max(0, tonumber(value) or 0)
    local idx = 1
    while n >= 1000 and idx < #SUFFIXES do
        n /= 1000
        idx += 1
    end
    if idx == 1 then
        return tostring(math.floor(n))
    end
    local rounded = math.floor(n * 10 + 0.5) / 10
    if rounded == math.floor(rounded) then
        return string.format("%d%s", rounded, SUFFIXES[idx])
    end
    return string.format("%.1f%s", rounded, SUFFIXES[idx])
end

function BoardFormat.duration(seconds: number): string
    local total = math.max(0, math.floor(tonumber(seconds) or 0))
    if total >= 86400 then
        local d = math.floor(total / 86400)
        local h = math.floor((total % 86400) / 3600)
        return string.format("%dd %dh", d, h)
    elseif total >= 3600 then
        local h = math.floor(total / 3600)
        local m = math.floor((total % 3600) / 60)
        return string.format("%dh %dm", h, m)
    elseif total >= 60 then
        local m = math.floor(total / 60)
        local s = total % 60
        return string.format("%dm %02ds", m, s)
    end
    return string.format("%ds", total)
end

return BoardFormat
