--!strict
-- Pure row builder for the Enchants Ui tab.

local EnchantRows = {}

local function formatStats(stats: { [string]: number }?): string
    if type(stats) ~= "table" then
        return ""
    end
    local keys: { string } = {}
    for stat in pairs(stats) do
        table.insert(keys, stat)
    end
    table.sort(keys)
    local parts: { string } = {}
    for _, stat in ipairs(keys) do
        local val = stats[stat]
        if val < 1 and val > -1 then
            table.insert(parts, `+{math.round(val * 100)}% {stat}`)
        else
            table.insert(parts, `+{val} {stat}`)
        end
    end
    return table.concat(parts, ", ")
end

function EnchantRows.build(state: any): { any }
    local rows: { any } = {
        {
            Id = "reroll",
            Label = "Reroll Enchants",
            Value = `{state.RerollCost or 0} coins · {state.LockedCount or 0} locked`,
            Action = "buy",
            Enabled = state.CanReroll == true,
        },
    }

    for _, slot in ipairs(state.Slots or {}) do
        local lockTag = if slot.Locked then "[LOCKED]" else "[UNLOCKED]"
        local label = if slot.Enchant then `{slot.Enchant.Title} {slot.Enchant.Roman}` else `Slot {slot.Slot} (Empty)`
        local statText = if slot.Enchant then formatStats(slot.Enchant.Stats) else "Roll to unlock"
        table.insert(rows, {
            Id = `slot_{slot.Slot}`,
            Label = label,
            Value = `{statText} · {lockTag}`,
            Action = "buy",
            Enabled = true,
        })
    end

    return rows
end

return EnchantRows
