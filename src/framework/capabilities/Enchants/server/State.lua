--!strict
-- Per-player enchant slots, locks, rerolls, and snapshot push helper.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Roll = require(ReplicatedStorage.Framework.Capability.Enchants.Roll)

local State = {}

function State.new(deps: {
    config: Roll.EnchantConfig,
    economy: any,
    stateEvent: RemoteEvent,
    rolledEvent: RemoteEvent,
    rolledSignal: any,
}): any
    local slots: { [Player]: { Roll.SlotEntry } } = {}
    local locks: { [Player]: { [number]: boolean } } = {}

    local function countLocks(lockMap: { [number]: boolean }?): number
        if not lockMap then
            return 0
        end
        local count = 0
        for i = 1, deps.config.MaxSlots do
            if lockMap[i] == true then
                count += 1
            end
        end
        return count
    end

    local function push(player: Player): Roll.EnchantSnapshot
        local coins = deps.economy.get(player)
        local snap = Roll.snapshot(deps.config, slots[player], locks[player], coins)
        deps.stateEvent:FireClient(player, snap)
        return snap
    end

    local function toggleLock(player: Player, slotIndex: any): (boolean, string?)
        if type(slotIndex) ~= "number" or slotIndex ~= math.floor(slotIndex) then
            return false, "Invalid slot"
        end
        if slotIndex < 1 or slotIndex > deps.config.MaxSlots then
            return false, "Slot out of range"
        end
        local map = locks[player]
        if not map then
            map = {}
            locks[player] = map
        end
        map[slotIndex] = not (map[slotIndex] == true)
        push(player)
        return true, nil
    end

    local function reroll(player: Player): (boolean, string?)
        local lockMap = locks[player]
        local lockedCount = countLocks(lockMap)
        if lockedCount >= deps.config.MaxSlots then
            return false, "All slots locked"
        end
        local cost = Roll.rerollCost(deps.config, lockedCount)
        local coins = deps.economy.get(player)
        if coins < cost then
            return false, "Not enough coins"
        end
        if cost > 0 then
            deps.economy.add(player, -cost, "enchant_reroll")
        end
        slots[player] = Roll.rollSlots(deps.config, slots[player], lockMap)
        local snap = push(player)
        deps.rolledEvent:FireClient(player, snap)
        deps.rolledSignal:fire(player, snap.Slots, snap.Bonuses)
        return true, nil
    end

    local function getBonuses(player: Player): Roll.StatMap
        return Roll.bonuses(deps.config, slots[player])
    end

    local function clear(player: Player)
        slots[player] = nil
        locks[player] = nil
    end

    return {
        push = push,
        toggleLock = toggleLock,
        reroll = reroll,
        getBonuses = getBonuses,
        clear = clear,
    }
end

return State
