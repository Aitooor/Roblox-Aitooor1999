--!strict
-- DungeonRuns (client): converts a dungeon snapshot into Ui rows.

local DungeonRows = {}

local function formatTime(seconds: number?): string
    if type(seconds) ~= "number" then
        return "No clear"
    end
    return string.format("Best %.1fs", seconds)
end

function DungeonRows.build(snapshot: any): { any }
    local list: { any } = {}
    local stages: { any } = if snapshot and snapshot.Stages then snapshot.Stages else {}
    local activeId: string? = if snapshot then snapshot.ActiveStageId else nil
    for _, row in ipairs(stages) do
        local status = if activeId == row.Id
            then "ACTIVE"
            elseif not row.Unlocked then `Locked ({row.Requires})`
            elseif row.Cleared then formatTime(row.BestTime)
            else "Ready"
        local costText = if row.EntryCost > 0 then `{row.EntryCost}c` else "Free"
        table.insert(list, {
            Id = row.Id,
            Label = `{row.Name} ({row.HpMult}x HP · {row.RewardMult}x Rew)`,
            Value = `{costText} · {status}`,
            Action = "buy",
            Enabled = row.CanEnter == true,
        })
    end
    return list
end

return DungeonRows
