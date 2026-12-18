--!strict
-- IndexRows: turns a collection snapshot into Ui rows.

local IndexRows = {}

function IndexRows.build(state: any): { any }
    local list: { any } = {}
    local c = state.Completion
    table.insert(list, {
        Id = "summary",
        Label = "Discovered",
        Value = `{c.Discovered}/{c.Total} ({c.Percent}%)`,
        Action = "none",
        Enabled = false,
    })
    for _, m in ipairs(state.Milestones or {}) do
        table.insert(list, {
            Id = m.Id,
            Label = m.Label,
            Value = if m.Claimed then "CLAIMED" else `{m.RequiredCount} found · +{m.RewardCoins} coins`,
            Action = "claim",
            Enabled = m.Claimable == true,
        })
    end
    for _, e in ipairs(state.Entries or {}) do
        table.insert(list, {
            Id = e.Id,
            Label = if e.Discovered then e.Title else "???",
            Value = if e.Discovered then `{e.Category} · {e.Rarity}` else "Undiscovered",
            Action = "none",
            Enabled = false,
        })
    end
    return list
end

return IndexRows
