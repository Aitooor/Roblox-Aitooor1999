--!strict
-- Default rarity tiers, display odds, colors, multipliers, and roll cost for Auras.

local Types = require("./CatalogTypes")

local Defaults = {}

Defaults.ROLL_COST = 25

Defaults.RARITIES = {
    common = { Odds = "1 in 2", Weight = 5000, Color = { R = 190, G = 198, B = 210 }, Coins = 1.05, Luck = 1.05 },
    rare = { Odds = "1 in 10", Weight = 1000, Color = { R = 70, G = 165, B = 255 }, Coins = 1.15, Luck = 1.15 },
    epic = { Odds = "1 in 50", Weight = 200, Color = { R = 175, G = 85, B = 255 }, Coins = 1.35, Luck = 1.3 },
    legendary = { Odds = "1 in 250", Weight = 40, Color = { R = 255, G = 195, B = 50 }, Coins = 1.75, Luck = 1.6 },
    mythic = { Odds = "1 in 1,000", Weight = 10, Color = { R = 255, G = 60, B = 100 }, Coins = 2.5, Luck = 2.0 },
    secret = { Odds = "1 in 10,000", Weight = 1, Color = { R = 110, G = 255, B = 230 }, Coins = 5.0, Luck = 3.0 },
} :: { [string]: { Odds: string, Weight: number, Color: Types.RgbColor, Coins: number, Luck: number } }

Defaults.AURAS = {
    { Id = "spark", Title = "Spark", Rarity = "common" },
    { Id = "azure_pulse", Title = "Azure Pulse", Rarity = "rare" },
    { Id = "violet_nova", Title = "Violet Nova", Rarity = "epic" },
    { Id = "solar_flare", Title = "Solar Flare", Rarity = "legendary" },
    { Id = "crimson_eclipse", Title = "Crimson Eclipse", Rarity = "mythic" },
    { Id = "void_singularity", Title = "Void Singularity", Rarity = "secret" },
} :: { { Id: string, Title: string, Rarity: Types.Rarity } }

return Defaults
