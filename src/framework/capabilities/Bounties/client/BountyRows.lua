--!strict
-- Bounties (client): turns a board snapshot into Ui rows.

local BountyRows = {}

function BountyRows.build(snapshot: any): { any }
    local list: { any } = {}
    local top: { any } = if snapshot and snapshot.Top then snapshot.Top else {}
    for index, entry in ipairs(top) do
        table.insert(list, {
            Id = entry.PlayerId,
            Label = `#{index} {entry.Name}`,
            Value = `{entry.Bounty} coins`,
            Action = "none",
            Enabled = false,
        })
    end
    if #list == 0 then
        table.insert(list, { Id = "empty", Label = "No one is wanted", Value = "", Action = "none", Enabled = false })
    end
    return list
end

return BountyRows
