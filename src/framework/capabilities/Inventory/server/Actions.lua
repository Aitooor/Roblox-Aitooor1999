--!strict
-- Inventory Actions: grant, equip, and unequip mutations with persistence and sync.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Bag = require(ReplicatedStorage.Framework.Capability.Inventory.Bag)

local Actions = {}

function Actions.new(catalog: { Bag.Item }, store: any, changed: any, push: (Player) -> ())
    local function grant(player: Player, itemId: string, amount: number?): (boolean, string?)
        local item = Bag.find(catalog, itemId)
        if not item then
            return false, "unknown item"
        end
        local state = store.stateFor(player)
        Bag.addItem(state, catalog, itemId, amount)
        store.persistCount(player, itemId, Bag.countOf(state, itemId))
        changed:fire(player, state)
        push(player)
        return true, nil
    end

    local function equip(player: Player, itemId: string): (boolean, string?)
        local state = store.stateFor(player)
        local ok, reason = Bag.equip(state, catalog, itemId)
        if not ok then
            return false, reason
        end
        local item = Bag.find(catalog, itemId)
        if item then
            store.persistSlot(player, item.Slot, item.Id)
        end
        changed:fire(player, state)
        push(player)
        return true, nil
    end

    local function unequip(player: Player, slotOrItemId: string): (boolean, string?)
        local state = store.stateFor(player)
        local targetSlot: Bag.Slot? = nil
        if slotOrItemId == "Weapon" or slotOrItemId == "Armor" or slotOrItemId == "Accessory" then
            targetSlot = slotOrItemId :: Bag.Slot
        else
            local item = Bag.find(catalog, slotOrItemId)
            if item then
                targetSlot = item.Slot
            end
        end

        local ok, reason = Bag.unequip(state, catalog, slotOrItemId)
        if not ok then
            return false, reason
        end
        if targetSlot then
            store.persistSlot(player, targetSlot, nil)
        end
        changed:fire(player, state)
        push(player)
        return true, nil
    end

    return {
        grant = grant,
        equip = equip,
        unequip = unequip,
    }
end

return Actions
