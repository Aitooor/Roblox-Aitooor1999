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

return Climates
