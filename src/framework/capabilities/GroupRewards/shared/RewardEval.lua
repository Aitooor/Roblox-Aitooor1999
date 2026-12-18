--!strict
-- Pure claim eligibility checks for group rewards. No Roblox API.

local RewardTypes = require("./RewardTypes")

local RewardEval = {}

function RewardEval.canClaimGroupChest(
    config: RewardTypes.Config,
    isMember: boolean,
    lastClaimAt: number?,
    now: number
): (boolean, string?, number)
    if not isMember then
        return false, "join the group first", 0
    end
    if lastClaimAt == nil then
        return true, nil, 0
    end
    local remaining = lastClaimAt + config.CooldownSeconds - now
    if remaining > 0 then
        return false, "on cooldown", remaining
    end
    return true, nil, 0
end

function RewardEval.canClaimMilestone(
    milestone: RewardTypes.Milestone,
    currentLikes: number,
    claimedMap: { [string]: boolean }
): (boolean, string?)
    if claimedMap[milestone.Id] then
        return false, "already claimed"
    end
    if currentLikes < milestone.TargetLikes then
        return false, "not enough likes"
    end
    return true, nil
end

return RewardEval
