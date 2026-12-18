--!strict
-- Default fish catalog and config normalisation.

local CatchTypes = require("./CatchTypes")

export type Config = CatchTypes.Config
export type Fish = CatchTypes.Fish

local CatchDefaults = {}

CatchDefaults.FISH = {
    { Name = "Sardine", Rarity = "common", MinKg = 0.1, MaxKg = 0.6, BaseValue = 8 },
    { Name = "Trout", Rarity = "common", MinKg = 0.5, MaxKg = 3, BaseValue = 14 },
    { Name = "Bass", Rarity = "rare", MinKg = 1, MaxKg = 6, BaseValue = 40 },
    { Name = "Pufferfish", Rarity = "epic", MinKg = 2, MaxKg = 8, BaseValue = 110 },
    { Name = "Swordfish", Rarity = "legendary", MinKg = 20, MaxKg = 90, BaseValue = 380 },
    { Name = "Kraken Pup", Rarity = "mythic", MinKg = 50, MaxKg = 250, BaseValue = 1500 },
} :: { Fish }

local function num(value: any, default: number, lo: number, hi: number): number
    if type(value) ~= "number" or value ~= value then
        return default
    end
    return math.clamp(value, lo, hi)
end

function CatchDefaults.normalise(config: any): Config
    local raw: any = type(config) == "table" and (config.Fishing or config) or {}
    local fish: { Fish } = {}
    if type(raw.Fish) == "table" then
        for _, entry: any in ipairs(raw.Fish) do
            if type(entry) == "table" and type(entry.Name) == "string" and CatchTypes.RARITY_WEIGHT[entry.Rarity] then
                local minKg = num(entry.MinKg, 0.1, 0.001, 100000)
                local maxKg = math.max(minKg, num(entry.MaxKg, minKg, 0.001, 100000))
                local value = num(entry.BaseValue, 1, 0, 1e9)
                table.insert(
                    fish,
                    { Name = entry.Name, Rarity = entry.Rarity, MinKg = minKg, MaxKg = maxKg, BaseValue = value }
                )
            end
        end
    end
    return {
        Fish = #fish > 0 and fish or CatchDefaults.FISH,
        ShinyChance = num(raw.ShinyChance, 0.05, 0, 1),
        ShinyMultiplier = num(raw.ShinyMultiplier, 2.5, 1, 100),
        ZoneWidth = num(raw.ZoneWidth, 0.2, 0.05, 0.9),
        PerfectRatio = num(raw.PerfectRatio, 0.25, 0.05, 1),
    }
end

return CatchDefaults
