--!strict
-- SkillTree (client): turns snapshot rows into Ui rows.

local TreeRows = {}

function TreeRows.build(state: { any }): { any }
    local list: { any } = {}
    for _, row in ipairs(state) do
        local cost = if row.Status == "MAX" or row.NextCost == nil then "MAX" else `{row.NextCost}`
        if row.Status == "LOCKED" then
            cost = "LOCKED"
        end
        table.insert(list, {
            Id = row.Id,
            Label = `[{row.Branch}] {row.Title}`,
            Value = `{row.Rank}/{row.MaxRank} · {cost}`,
            Action = "buy",
            Enabled = row.Status == "READY",
        })
    end
    return list
end

return TreeRows
