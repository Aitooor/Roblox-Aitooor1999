--!strict
-- Owned counts and equipped slots of one player's bag.

local Types = require("./Types")

local State = {}

function State.find(catalog: { Types.Item }, id: string): (Types.Item?, number?)
    for index, item in ipairs(catalog) do
        if item.Id == id then
            return item, index
        end
    end
    return nil, nil
end

function State.empty(): Types.State
    return {
        Items = {},
        Equipped = {},
    }
end

function State.countOf(state: Types.State, itemId: string): number
    return state.Items[itemId] or 0
end

function State.hasItem(state: Types.State, itemId: string): boolean
    return (state.Items[itemId] or 0) > 0
end

function State.addItem(state: Types.State, catalog: { Types.Item }, itemId: string, amount: number?): Types.State
    local item = State.find(catalog, itemId)
    if not item then
        error(`unknown item "{itemId}"`, 2)
    end
    local delta = if amount == nil then 1 else amount
    if type(delta) ~= "number" or delta ~= delta or delta <= 0 or delta % 1 ~= 0 then
        error("amount must be a positive whole number", 2)
    end
    state.Items[itemId] = (state.Items[itemId] or 0) + delta
    return state
end

function State.equip(state: Types.State, catalog: { Types.Item }, itemId: string): (boolean, string?)
    local item = State.find(catalog, itemId)
    if not item then
        return false, "unknown item"
    end
    if not State.hasItem(state, itemId) then
        return false, "item not owned"
    end
    if state.Equipped[item.Slot] == itemId then
        return false, "already equipped"
    end
    state.Equipped[item.Slot] = itemId
    return true, nil
end

function State.unequip(state: Types.State, catalog: { Types.Item }, slotOrItemId: string): (boolean, string?)
    if Types.isSlot(slotOrItemId) then
        local slot = slotOrItemId :: Types.Slot
        if state.Equipped[slot] == nil then
            return false, "slot is empty"
        end
        state.Equipped[slot] = nil
        return true, nil
    end

    local item = State.find(catalog, slotOrItemId)
    if not item then
        return false, "unknown item"
    end
    if state.Equipped[item.Slot] ~= item.Id then
        return false, "item not equipped"
    end
    state.Equipped[item.Slot] = nil
    return true, nil
end

return State
