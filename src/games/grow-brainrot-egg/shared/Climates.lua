--!strict
-- Pure catalog of 5 mutant weather climates affecting meteor mutation odds.

export type Climate = {
    id: string,
    nameKey: string,
    mutBonus: number,
    color: { number },
    durationSec: number,
}

local Climates = {}

local LIST: { Climate } = {
    { id = "clear", nameKey = "climate_clear", mutBonus = 1.0, color = { 210, 220, 255 }, durationSec = 90 },
    { id = "gold_rain", nameKey = "climate_gold", mutBonus = 1.8, color = { 255, 212, 86 }, durationSec = 90 },
    { id = "neon_storm", nameKey = "climate_neon", mutBonus = 2.5, color = { 82, 255, 168 }, durationSec = 90 },
    { id = "galaxy_eclipse", nameKey = "climate_galaxy", mutBonus = 3.5, color = { 166, 98, 255 }, durationSec = 90 },
    { id = "glitch_surge", nameKey = "climate_glitch", mutBonus = 5.0, color = { 255, 58, 128 }, durationSec = 60 },
}

function Climates.list(): { Climate }
    return LIST
end

function Climates.byIndex(idx: number): Climate
    local i = ((idx - 1) % #LIST) + 1
    return LIST[i]
end

-- Unix day 0 was Thursday. On Friday and Saturday replace clear skies
-- with the featured weather without changing the length of the cycle.
function Climates.at(now: number): (Climate, number, boolean)
    local day = math.floor(now / 86400)
    local weekday = day % 7
    local weekend = weekday == 1 or weekday == 2
    local cycle = 0
    for _, c in LIST do
        cycle += c.durationSec
    end
    local offset = now % 86400 % cycle
    local midnight = 86400 - now % 86400
    for i, c in LIST do
        if offset < c.durationSec then
            local remaining = math.min(midnight, c.durationSec - offset)
            if weekend and i == 1 then
                local week = math.floor((day - 1) / 7)
                return LIST[2 + week % (#LIST - 1)], remaining, true
            end
            return c, remaining, false
        end
        offset -= c.durationSec
    end
    return LIST[1], 1, false
end

return Climates
