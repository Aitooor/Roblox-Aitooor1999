--!strict
-- Roller (server/Gacha): validates coin spend, rolls weighted rarity with pity, grants items, and fires Gacha/Result.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Odds = require(ReplicatedStorage.Framework.Capability.Gacha.Odds)

local PITY_COUNTER = "gacha_pity"

local Roller = {}

export type Deps = {
    persistence: any,
    economy: any,
    spec: any,
    stateSync: any,
    resultEvent: RemoteEvent,
    rolledSignal: any,
}

local function buildItemPayload(picked: any, rarity: string): { [string]: any }
    if type(picked) == "table" then
        return {
            Id = picked.Id,
            Name = picked.Name,
            Slot = picked.Slot,
            Rarity = picked.Rarity,
            Stats = picked.Stats,
        }
    end
    return {
        Id = `mystery_{string.lower(rarity)}`,
        Name = `{rarity} Relic`,
        Slot = "Accessory",
        Rarity = rarity,
        Stats = { Attack = 0, Defense = 0, Speed = 0 },
    }
end

function Roller.new(deps: Deps)
    local persistence = deps.persistence
    local economy = deps.economy
    local spec = deps.spec
    local stateSync = deps.stateSync
    local resultEvent = deps.resultEvent
    local rolledSignal = deps.rolledSignal

    local inventoryApi: any = nil

    local function roll(player: Player): (boolean, any)
        local ok, reason = Odds.canRoll(economy.get(player), spec)
        if not ok then
            return false, reason
        end

        economy.add(player, -spec.Cost, "gacha_roll")
        local currentPity = stateSync.pityOf(player)
        local rarity, nextPity, isPity = Odds.rollRarity(spec, currentPity, math.random())
        persistence.setCounter(player, PITY_COUNTER, nextPity)

        local pool = if inventoryApi and type(inventoryApi.catalog) == "table" then inventoryApi.catalog else {}
        local picked = Odds.pickItem(pool, rarity, math.random())
        local itemPayload = buildItemPayload(picked, rarity)
        if type(picked) == "table" and inventoryApi and type(inventoryApi.grant) == "function" then
            inventoryApi.grant(player, picked.Id, 1)
        end

        local result = {
            Item = itemPayload,
            Rarity = rarity,
            IsPity = isPity,
            Pity = nextPity,
            PityThreshold = spec.PityThreshold,
        }

        resultEvent:FireClient(player, result)
        rolledSignal:fire(player, result)
        stateSync.push(player)
        return true, result
    end

    local function setInventory(api: any)
        inventoryApi = api
    end

    return {
        roll = roll,
        setInventory = setInventory,
    }
end

return Roller
