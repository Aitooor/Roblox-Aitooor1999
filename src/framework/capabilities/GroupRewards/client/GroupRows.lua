--!strict
-- Builds Ui rows for the GROUP tab from a server snapshot.

local GroupRows = {}

local function formatRemaining(seconds: number): string
    local hours = math.floor(seconds / 3600)
    local mins = math.floor((seconds % 3600) / 60)
    return `{hours}h {mins}m left`
end

function GroupRows.build(state: any): { any }
    local list: { any } = {}
    local chestValue: string
    if not state.IsMember then
        chestValue = "Join the group to unlock"
    elseif state.ChestClaimable then
        chestValue = `Ready · +{state.ChestCoins} coins`
    else
        chestValue = formatRemaining(state.ChestRemaining or 0)
    end
    table.insert(list, {
        Id = "chest",
        Label = "Group Chest",
        Value = chestValue,
        Action = "claim",
        Enabled = state.ChestClaimable == true,
    })
    for _, m in ipairs(state.Milestones or {}) do
        local value = `{state.Likes}/{m.TargetLikes} likes · +{m.RewardCoins} coins`
        if m.Claimed then
            value = `Claimed · +{m.RewardCoins} coins`
        end
        table.insert(list, {
            Id = m.Id,
            Label = m.Label,
            Value = value,
            Action = "claim",
            Enabled = m.Claimable == true,
        })
    end
    return list
end

return GroupRows
