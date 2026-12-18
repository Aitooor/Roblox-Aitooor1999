--!strict
-- Pure chest roll, cooldown/cost checks, and snapshot builder for TreasureChest.

local LootTypes = require("./LootTypes")

type RarityTier = LootTypes.RarityTier
type ChestConfig = LootTypes.ChestConfig
type RollResult = LootTypes.RollResult
type ChestSnapshot = LootTypes.ChestSnapshot

local LootRoll = {}
local EPIC_RANK = LootTypes.RARITY_RANK.epic

local function pickWeighted(tiers: { RarityTier }, unit: number): RarityTier
    local total = 0
    for _, tier in ipairs(tiers) do
        total += tier.Weight
    end
    local target, cumulative = unit * total, 0
    for _, tier in ipairs(tiers) do
        cumulative += tier.Weight
        if target < cumulative then
            return tier
        end
    end
    return tiers[#tiers]
end

local function epicPlusTiers(tiers: { RarityTier }): { RarityTier }
    local filtered: { RarityTier } = {}
    for _, tier in ipairs(tiers) do
        if (LootTypes.RARITY_RANK[tier.Rarity] or 0) >= EPIC_RANK then
            table.insert(filtered, tier)
        end
    end
    return if #filtered > 0 then filtered else tiers
end

function LootRoll.canOpen(
    chest: ChestConfig,
    coins: number,
    now: number,
    lastOpenedAt: number?
): (boolean, string?, number)
    if lastOpenedAt and lastOpenedAt > 0 and chest.Cooldown > 0 then
        local elapsed = now - lastOpenedAt
        if elapsed < chest.Cooldown then
            return false, "cooldown", math.ceil(chest.Cooldown - elapsed)
        end
    end
    if coins < chest.Cost then
        return false, "insufficient_coins", 0
    end
    return true, nil, 0
end

function LootRoll.roll(chest: ChestConfig, pityCount: number, rng: (() -> number)?): RollResult
    local unit = math.clamp(if rng then rng() else math.random(), 0, 0.999999999)
    local pityTriggered = chest.PityThreshold > 0 and (pityCount + 1) >= chest.PityThreshold
    local pool = if pityTriggered then epicPlusTiers(chest.Tiers) else chest.Tiers
    local tier = pickWeighted(pool, unit)

    local pityReset = pityTriggered or (LootTypes.RARITY_RANK[tier.Rarity] or 0) >= EPIC_RANK
    local newPity = if pityReset then 0 else pityCount + 1
    return {
        Rarity = tier.Rarity,
        RewardCoins = math.max(1, math.round(chest.Cost * tier.Multiplier)),
        Label = tier.Label,
        Color = tier.Color,
        BeamHeight = tier.BeamHeight,
        PityReset = pityReset,
        NewPity = newPity,
    }
end

function LootRoll.snapshot(
    chests: { ChestConfig },
    coins: number,
    cooldowns: { [string]: number }?,
    now: number
): { ChestSnapshot }
    local list: { ChestSnapshot } = {}
    local map = cooldowns or ({} :: { [string]: number })
    for _, chest in ipairs(chests) do
        local ok, reason, remaining = LootRoll.canOpen(chest, coins, now, map[chest.Id])
        table.insert(list, {
            Id = chest.Id,
            Label = chest.Label,
            Cost = chest.Cost,
            Cooldown = chest.Cooldown,
            PityThreshold = chest.PityThreshold,
            CanOpen = ok,
            Reason = reason,
            Remaining = remaining,
        })
    end
    return list
end

return LootRoll
