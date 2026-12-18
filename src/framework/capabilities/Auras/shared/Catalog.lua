--!strict
-- Pure Auras catalog: normalisation, weighted roll, lookup, multipliers, and snapshot.

local Defaults = require("./CatalogDefaults")
local Roll = require("./CatalogRoll")
local Types = require("./CatalogTypes")

export type Rarity = Types.Rarity
export type RgbColor = Types.RgbColor
export type Multipliers = Types.Multipliers
export type Aura = Types.Aura
export type Catalog = Types.Catalog
export type AuraSnapshot = Types.AuraSnapshot

local Catalog = {}

local function buildAura(raw: any): Aura
    local rarity = (raw.Rarity or "common") :: Rarity
    local tier = Defaults.RARITIES[rarity] or Defaults.RARITIES.common
    local color = raw.Color or tier.Color
    return {
        Id = tostring(raw.Id),
        Title = tostring(raw.Title or raw.Id),
        Rarity = rarity,
        Odds = tostring(raw.Odds or tier.Odds),
        Weight = tonumber(raw.Weight) or tier.Weight,
        Color = {
            R = tonumber(color.R) or tier.Color.R,
            G = tonumber(color.G) or tier.Color.G,
            B = tonumber(color.B) or tier.Color.B,
        },
        Coins = tonumber(raw.Coins) or tier.Coins,
        Luck = tonumber(raw.Luck) or tier.Luck,
    }
end

function Catalog.normalise(config: any): Catalog
    local cfg = if type(config) == "table" and type(config.Auras) == "table" then config.Auras else config
    local hasCfg = type(cfg) == "table"
    local rollCost = if hasCfg
            and type(cfg.RollCost) == "number"
            and cfg.RollCost > 0
        then cfg.RollCost
        else Defaults.ROLL_COST
    local source = if hasCfg and type(cfg.Catalog) == "table" and #cfg.Catalog > 0 then cfg.Catalog else Defaults.AURAS

    local auras: { Aura } = {}
    local byId: { [string]: Aura } = {}
    for _, raw in ipairs(source) do
        local aura = buildAura(raw)
        table.insert(auras, aura)
        byId[aura.Id] = aura
    end

    return {
        RollCost = rollCost,
        Auras = auras,
        ById = byId,
    }
end

function Catalog.find(catalog: Catalog, id: string): Aura?
    return catalog.ById[id]
end

function Catalog.roll(catalog: Catalog, luckMultiplier: number?, rng: (() -> number)?): Aura
    return Roll.pick(catalog, luckMultiplier, rng)
end

function Catalog.multipliers(catalog: Catalog, equippedId: string?): Multipliers
    local aura = if equippedId then catalog.ById[equippedId] else nil
    if not aura then
        return { Coins = 1, Luck = 1 }
    end
    return { Coins = aura.Coins, Luck = aura.Luck }
end

function Catalog.snapshot(catalog: Catalog, owned: { [string]: boolean }, equippedId: string?): { AuraSnapshot }
    local list: { AuraSnapshot } = {}
    for _, aura in ipairs(catalog.Auras) do
        table.insert(list, {
            Id = aura.Id,
            Title = aura.Title,
            Rarity = aura.Rarity,
            Odds = aura.Odds,
            Color = aura.Color,
            Coins = aura.Coins,
            Luck = aura.Luck,
            Owned = owned[aura.Id] == true,
            Equipped = equippedId == aura.Id,
        })
    end
    return list
end

return Catalog
