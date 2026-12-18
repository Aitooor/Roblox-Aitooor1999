--!strict
-- Inventory Rows: builds UI row descriptors and resolves owned items from client state.

local Rows = {}

function Rows.findItemById(state: any, id: string): any
    if not state then
        return nil
    end
    for _, item in ipairs(state.Items or {}) do
        if item.Id == id then
            return item
        end
    end
    return nil
end

function Rows.build(state: any): { any }
    local list: { any } = {}
    local stats = if type(state.Stats) == "table" then state.Stats else {}
    local atk = stats.Attack or 0
    local def = stats.Defense or 0
    local spd = stats.Speed or 0
    table.insert(list, {
        Id = "inv_stats",
        Label = "EQUIPPED STATS",
        Value = `ATK {atk} · DEF {def} · SPD {spd}`,
        Action = "none",
        Enabled = false,
    })

    local ownedCount = 0
    for _, item in ipairs(state.Items or {}) do
        if item.Owned then
            ownedCount += 1
            local countTag = if (item.Count or 1) > 1 then ` x{item.Count}` else ""
            local statusText = if item.Equipped then "EQUIPPED · UNEQUIP" else "OWNED · EQUIP"
            table.insert(list, {
                Id = item.Id,
                Label = `{item.Name}{countTag}`,
                Value = `[{item.Rarity} {item.Slot}] {statusText}`,
                Action = "claim",
                Enabled = true,
            })
        end
    end

    if ownedCount == 0 then
        table.insert(list, {
            Id = "inv_empty",
            Label = "Bag is empty",
            Value = "Roll in GACHA to find gear!",
            Action = "none",
            Enabled = false,
        })
    end

    return list
end

return Rows
