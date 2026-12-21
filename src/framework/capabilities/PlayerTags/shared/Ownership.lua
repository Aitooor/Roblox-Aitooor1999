--!strict
-- Pure ownership string and rank helpers for player tags and statuses.

export type RankInfo = {
    icon: string,
    title: string,
    colorHex: string,
}

local Ownership = {}

function Ownership.hasOwned(raw: any, id: string): boolean
    if type(raw) ~= "string" or raw == "" or type(id) ~= "string" or id == "" then
        return false
    end
    return string.find("|" .. raw .. "|", "|" .. id .. "|", 1, true) ~= nil
end

function Ownership.addOwned(raw: any, id: string): string
    local str = if type(raw) == "string" then raw else ""
    if Ownership.hasOwned(str, id) then
        return str
    end
    return if str == "" then id else str .. "|" .. id
end

function Ownership.levelFromXp(xp: number?): number
    return 1 + math.floor(math.sqrt(math.max(0, xp or 0) / 25))
end

function Ownership.rankFor(level: number, wins: number?): RankInfo
    local w = wins or 0
    local effective = math.max(level, if w >= 7 then 15 elseif w >= 3 then 10 elseif w >= 1 then 3 else 1)
    if effective >= 15 then
        return { icon = "🔥", title = "LEGEND", colorHex = "ff6ee7" }
    elseif effective >= 10 then
        return { icon = "👑", title = "MASTER", colorHex = "ffd257" }
    elseif effective >= 6 then
        return { icon = "⚡", title = "HUNTER", colorHex = "5bffb0" }
    elseif effective >= 3 then
        return { icon = "🧭", title = "EXPLORER", colorHex = "5ceeff" }
    end
    return { icon = "⭐", title = "ROOKIE", colorHex = "e6ecff" }
end

return Ownership
