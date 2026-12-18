--!strict
-- Coordinates tycoon pad unlocks, purchases, and structure instantiation.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Blueprint = require(ReplicatedStorage.Framework.Capability.Tycoon.Blueprint)
local PadBuilder = require(script.Parent.PadBuilder)
local StructureBuilder = require(script.Parent.StructureBuilder)

local PurchaseService = {}

export type Deps = {
    pads: { Blueprint.Pad },
    persistence: any,
    economy: any,
    unlockedSignal: any,
    structuresFolder: Folder,
    padParts: { [string]: Part },
}

export type Service = {
    unlockedMapFor: (player: Player) -> { [string]: boolean },
    tryPurchase: (player: Player, pad: Blueprint.Pad) -> boolean,
    syncPlayer: (player: Player) -> (),
}

function PurchaseService.new(deps: Deps): Service
    local builtStructures: { [string]: Model } = {}

    local function unlockedMapFor(player: Player): { [string]: boolean }
        local map: { [string]: boolean } = {}
        for _, pad in ipairs(deps.pads) do
            if deps.persistence.hasReward(player, Blueprint.unlockKey(pad)) then
                map[pad.Id] = true
            end
        end
        return map
    end

    local function markPadBuilt(pad: Blueprint.Pad)
        if not builtStructures[pad.Id] then
            builtStructures[pad.Id] = StructureBuilder.build(pad, deps.structuresFolder)
        end
        PadBuilder.markOwned(deps.padParts[pad.Id], pad)
    end

    local function tryPurchase(player: Player, pad: Blueprint.Pad): boolean
        local unlocked = unlockedMapFor(player)
        if not Blueprint.canPurchase(pad, unlocked, deps.economy.get(player)) then
            return false
        end
        if pad.Cost > 0 then
            deps.economy.add(player, -pad.Cost, `tycoon_{pad.Id}`)
        end
        deps.persistence.markReward(player, Blueprint.unlockKey(pad))
        markPadBuilt(pad)
        deps.unlockedSignal:fire(player, pad.Id)
        return true
    end

    local function syncPlayer(player: Player)
        for _, pad in ipairs(deps.pads) do
            if deps.persistence.hasReward(player, Blueprint.unlockKey(pad)) then
                markPadBuilt(pad)
            end
        end
    end

    return {
        unlockedMapFor = unlockedMapFor,
        tryPurchase = tryPurchase,
        syncPlayer = syncPlayer,
    }
end

return PurchaseService
