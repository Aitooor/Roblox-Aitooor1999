--!strict
-- Derived views of a bag: equipped stat totals and the UI snapshot.

local State = require("./State")
local Types = require("./Types")

local Summary = {}

function Summary.statTotals(state: Types.State, catalog: { Types.Item }): Types.Stats
    local totals: Types.Stats = { Attack = 0, Defense = 0, Speed = 0 }
    for _, slot in ipairs(Types.SLOTS) do
        local equippedId = state.Equipped[slot :: Types.Slot]
        if equippedId then
            local item = State.find(catalog, equippedId)
            if item then
                totals.Attack += item.Stats.Attack
                totals.Defense += item.Stats.Defense
                totals.Speed += item.Stats.Speed
            end
        end
    end
    return totals
end

function Summary.snapshot(state: Types.State, catalog: { Types.Item }): { Types.SnapshotEntry }
    local entries: { Types.SnapshotEntry } = {}
    for _, item in ipairs(catalog) do
        local count = state.Items[item.Id] or 0
        table.insert(entries, {
            Id = item.Id,
            Name = item.Name,
            Slot = item.Slot,
            Rarity = item.Rarity,
            Stats = {
                Attack = item.Stats.Attack,
                Defense = item.Stats.Defense,
                Speed = item.Stats.Speed,
            },
            Count = count,
            Owned = count > 0,
            Equipped = state.Equipped[item.Slot] == item.Id,
        })
    end
    return entries
end

return Summary
