--!strict
-- Inventory Store: loads, caches, and persists per-player item counts and equipped slots.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Bag = require(ReplicatedStorage.Framework.Capability.Inventory.Bag)

local Store = {}

local COUNT_PREFIX = "inv_count_"
local EQUIP_PREFIX = "inv_eq_"

local function countKey(itemId: string): string
    return `{COUNT_PREFIX}{itemId}`
end

local function equipKey(slot: string): string
    return `{EQUIP_PREFIX}{slot}`
end

function Store.new(persistence: any, catalog: { Bag.Item })
    local states: { [Player]: Bag.State } = {}

    local function load(player: Player): Bag.State
        local profile = persistence.get(player)
        local stats = profile.stats or {}
        local state = Bag.emptyState()

        for _, item in ipairs(catalog) do
            local count = stats[countKey(item.Id)] or 0
            if count > 0 then
                state.Items[item.Id] = count
            end
        end

        for _, slot in ipairs(Bag.SLOTS) do
            local idx = stats[equipKey(slot)] or 0
            if idx >= 1 and idx <= #catalog then
                local item = catalog[idx]
                if item and item.Slot == slot and Bag.hasItem(state, item.Id) then
                    state.Equipped[slot :: Bag.Slot] = item.Id
                end
            end
        end

        states[player] = state
        return state
    end

    local function stateFor(player: Player): Bag.State
        local existing = states[player]
        if existing then
            return existing
        end
        return load(player)
    end

    local function persistCount(player: Player, itemId: string, count: number)
        persistence.setCounter(player, countKey(itemId), count)
    end

    local function persistSlot(player: Player, slot: Bag.Slot, itemId: string?)
        if itemId == nil then
            persistence.setCounter(player, equipKey(slot), 0)
            return
        end
        local _, index = Bag.find(catalog, itemId)
        persistence.setCounter(player, equipKey(slot), index or 0)
    end

    local function clear(player: Player)
        states[player] = nil
    end

    return {
        load = load,
        stateFor = stateFor,
        persistCount = persistCount,
        persistSlot = persistSlot,
        clear = clear,
    }
end

return Store
