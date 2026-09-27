--!strict
-- Shared gameplay configuration. Keep tunable values here, out of the logic.

local Config = {
    GameName = "Orb Rush",

    -- Orbs
    OrbCount = 40,
    OrbRespawnSeconds = 6,
    CommonValue = 1,
    RareValue = 5,
    RareChance = 0.15,
    OrbHeight = 3.5,

    -- World
    MapRadius = 130,

    -- Time
    DayLengthSeconds = 240,
    AutosaveIntervalSeconds = 60,
}

return table.freeze(Config)
