--!strict
-- The built-in tycoon blueprint, used when a game configures none.

local Types = require("./Types")

local Defaults = {}

local DEFAULTS: { Types.Pad } = {
    {
        Id = "starter_dropper",
        Name = "Starter Dropper",
        Cost = 0,
        Depends = {},
        IncomePerSec = 2,
        Position = { -16, 1, -12 },
        Color = { 80, 220, 140 },
    },
    {
        Id = "ore_upgrader",
        Name = "Ore Upgrader",
        Cost = 50,
        Depends = { "starter_dropper" },
        IncomePerSec = 5,
        Position = { 0, 1, -12 },
        Color = { 90, 190, 255 },
    },
    {
        Id = "mega_dropper",
        Name = "Mega Dropper",
        Cost = 200,
        Depends = { "ore_upgrader" },
        IncomePerSec = 15,
        Position = { 16, 1, -12 },
        Color = { 185, 110, 255 },
    },
    {
        Id = "golden_refinery",
        Name = "Golden Refinery",
        Cost = 500,
        Depends = { "mega_dropper" },
        IncomePerSec = 40,
        Position = { 0, 1, -28 },
        Color = { 255, 205, 70 },
    },
}

function Defaults.pads(): { Types.Pad }
    return DEFAULTS
end

return Defaults
