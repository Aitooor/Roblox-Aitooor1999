-- Catálogo de Tags y Estados comprables con Robux (GamePass en producción; prueba gratis en Studio / Pueblo DEV).
local tags = {
    { id = "VIP", icon = "👑", label = "VIP", color = "ffd452", bg = "382a10", price = 29, passId = 0 },
    { id = "PRO67", icon = "⚡", label = "PRO 67", color = "5ceeff", bg = "102c38", price = 39, passId = 0 },
    { id = "AURAMAX", icon = "🔥", label = "AURA MAX", color = "ff6ee7", bg = "361233", price = 49, passId = 0 },
    { id = "CAZADOR", icon = "😈", label = "CAZADOR", color = "ff5272", bg = "38101c", price = 49, passId = 0 },
    { id = "FANTASMA", icon = "👻", label = "FANTASMA", color = "c4a3ff", bg = "23183b", price = 59, passId = 0 },
    { id = "MILLONARIO", icon = "💎", label = "MILLONARIO", color = "5bffb0", bg = "103326", price = 79, passId = 0 },
    { id = "LEYENDA", icon = "💀", label = "LEYENDA", color = "ff9447", bg = "381d0e", price = 99, passId = 0 },
    { id = "SUPREMO", icon = "🌟", label = "SUPREMO", color = "fff08a", bg = "332c10", price = 149, passId = 0 },
}

local statuses = {
    { id = "EQUIPO", icon = "⚔", label = "Buscando equipo", color = "7ad7ff", price = 19, passId = 0 },
    { id = "CHILL", icon = "😎", label = "Modo Chill", color = "7effd4", price = 19, passId = 0 },
    { id = "AFK", icon = "😴", label = "AFK", color = "c4cae8", price = 19, passId = 0 },
    { id = "RACHA", icon = "🔥", label = "En racha", color = "ff9f43", price = 29, passId = 0 },
    { id = "SINMIEDO", icon = "💀", label = "Sin miedo", color = "ff6b8b", price = 39, passId = 0 },
    { id = "VIGIA", icon = "🎯", label = "Cazando al Vigía", color = "c77dff", price = 49, passId = 0 },
    { id = "IMPARABLE", icon = "🚀", label = "Imparable", color = "9eff6a", price = 59, passId = 0 },
    { id = "TOPSERVER", icon = "👑", label = "Top del servidor", color = "ffd452", price = 79, passId = 0 },
}

local tagMap = {}
local statusMap = {}
local byPassId = {}

for _, item in tags do
    tagMap[item.id] = item
    if item.passId and item.passId > 0 then
        byPassId[item.passId] = { kind = "tag", item = item }
    end
end

for _, item in statuses do
    statusMap[item.id] = item
    if item.passId and item.passId > 0 then
        byPassId[item.passId] = { kind = "status", item = item }
    end
end

local function hasOwned(raw: any, id: string): boolean
    if type(raw) ~= "string" or raw == "" or type(id) ~= "string" or id == "" then
        return false
    end
    return string.find("|" .. raw .. "|", "|" .. id .. "|", 1, true) ~= nil
end

local function addOwned(raw: any, id: string): string
    local str = if type(raw) == "string" then raw else ""
    if hasOwned(str, id) then
        return str
    end
    return if str == "" then id else str .. "|" .. id
end

return {
    tags = tags,
    statuses = statuses,
    byPassId = byPassId,
    getTag = function(id: any)
        return if type(id) == "string" then tagMap[id] else nil
    end,
    getStatus = function(id: any)
        return if type(id) == "string" then statusMap[id] else nil
    end,
    hasOwned = hasOwned,
    addOwned = addOwned,
}
