--!strict
-- Mastery (client rows): formats Mastery track snapshots into Ui rows.

local MasteryRows = {}

function MasteryRows.build(snapshot: { any }): { any }
    local rows: { any } = {}
    for _, row in ipairs(snapshot) do
        local xpText = if row.NextXp > 0
            then string.format("Lv %d/%d (%d/%d XP)", row.Level, row.MaxLevel, row.Xp, row.NextXp)
            else string.format("Lv %d/%d (MAX)", row.Level, row.MaxLevel)
        local badge = if row.TotalMilestones > 0
            then string.format("%d/%d", row.UnlockedCount, row.TotalMilestones)
            else nil
        table.insert(rows, {
            id = "track_" .. tostring(row.Id),
            label = tostring(row.Label),
            sublabel = xpText,
            badge = badge,
        })
    end
    return rows
end

return MasteryRows
