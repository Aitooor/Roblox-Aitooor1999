--!strict
-- Pure catalog and unlock rules for the 3 Rebirth-gated progression islands.

export type ZoneSpec = {
    id: string,
    title: string,
    reqRebirths: number,
    mult: number,
    color: { number },
    angleDeg: number,
}

local ZONES: { ZoneSpec } = {
    {
        id = "crystal_ridge",
        title = "CRYSTAL RIDGE (R1)",
        reqRebirths = 1,
        mult = 2,
        color = { 82, 232, 255 },
        angleDeg = 30,
    },
    {
        id = "neon_volcano",
        title = "NEON VOLCANO (R3)",
        reqRebirths = 3,
        mult = 4,
        color = { 255, 118, 86 },
        angleDeg = 150,
    },
    {
        id = "galaxy_sanctum",
        title = "GALAXY SANCTUM (R5)",
        reqRebirths = 5,
        mult = 8,
        color = { 196, 112, 255 },
        angleDeg = 270,
    },
}

local RebirthZones = {}

function RebirthZones.list(): { ZoneSpec }
    return ZONES
end

function RebirthZones.byId(id: string): ZoneSpec?
    for _, z in ipairs(ZONES) do
        if z.id == id then
            return z
        end
    end
    return nil
end

function RebirthZones.isUnlocked(rebirths: number, zoneId: string): boolean
    local z = RebirthZones.byId(zoneId)
    return z ~= nil and (tonumber(rebirths) or 0) >= z.reqRebirths
end

function RebirthZones.multiplierFor(rebirths: number): number
    local r = tonumber(rebirths) or 0
    local best = 1
    for _, z in ipairs(ZONES) do
        if r >= z.reqRebirths and z.mult > best then
            best = z.mult
        end
    end
    return best
end

return RebirthZones
