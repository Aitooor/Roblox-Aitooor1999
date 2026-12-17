--!strict
-- Pure weighted loot drop tiers and deterministic roll logic.

local Drops = {}

export type Tier = {
    Rarity: string,
    Weight: number,
    Coins: number,
}

local DEFAULT_TIERS: { Tier } = {
    { Rarity = "Common", Weight = 60, Coins = 15 },
    { Rarity = "Rare", Weight = 25, Coins = 40 },
    { Rarity = "Epic", Weight = 12, Coins = 100 },
    { Rarity = "Legendary", Weight = 3, Coins = 250 },
}

local function cloneTiers(source: { Tier }): { Tier }
    local out: { Tier } = {}
    for _, tier in ipairs(source) do
        table.insert(out, { Rarity = tier.Rarity, Weight = tier.Weight, Coins = tier.Coins })
    end
    return out
end

function Drops.tiersOf(config: any): { Tier }
    if type(config) ~= "table" or type(config.LootTable) ~= "table" or type(config.LootTable.Tiers) ~= "table" then
        return cloneTiers(DEFAULT_TIERS)
    end
    local out: { Tier } = {}
    for _, raw in ipairs(config.LootTable.Tiers) do
        local entry: any = raw
        if type(entry) ~= "table" or type(entry.Rarity) ~= "string" or entry.Rarity == "" then
            error("LootTable tier must have a non-empty Rarity", 2)
        end
        if type(entry.Weight) ~= "number" or entry.Weight <= 0 then
            error(`LootTable tier {entry.Rarity} Weight must be > 0`, 2)
        end
        if type(entry.Coins) ~= "number" or entry.Coins < 0 then
            error(`LootTable tier {entry.Rarity} Coins must be >= 0`, 2)
        end
        table.insert(out, { Rarity = entry.Rarity, Weight = entry.Weight, Coins = math.floor(entry.Coins) })
    end
    if #out == 0 then
        error("LootTable.Tiers must not be empty", 2)
    end
    return out
end

function Drops.roll(tiers: { Tier }, r01: number): Tier
    if #tiers == 0 then
        error("tiers must not be empty", 2)
    end
    if type(r01) ~= "number" or r01 ~= r01 then
        error("r01 must be a valid number", 2)
    end
    local total = 0
    for _, tier in ipairs(tiers) do
        total += tier.Weight
    end
    local clamped = math.clamp(r01, 0, 0.999999999)
    local target = clamped * total
    local cumulative = 0
    for _, tier in ipairs(tiers) do
        cumulative += tier.Weight
        if target < cumulative then
            return tier
        end
    end
    return tiers[#tiers]
end

function Drops.percentages(tiers: { Tier }): { { Rarity: string, Percent: number, Coins: number } }
    local total = 0
    for _, tier in ipairs(tiers) do
        total += tier.Weight
    end
    local out: { { Rarity: string, Percent: number, Coins: number } } = {}
    for _, tier in ipairs(tiers) do
        local pct = if total > 0 then (tier.Weight / total) * 100 else 0
        table.insert(out, { Rarity = tier.Rarity, Percent = pct, Coins = tier.Coins })
    end
    return out
end

return Drops
