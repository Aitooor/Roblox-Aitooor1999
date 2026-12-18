--!strict
-- Group Chest + Like Goal rewards: config normalisation and state snapshots. No Roblox API.

local RewardEval = require("./RewardEval")
local RewardTypes = require("./RewardTypes")

export type Config = RewardTypes.Config
export type Milestone = RewardTypes.Milestone

local Rewards = {}

local function nonNeg(value: any, fallback: number, label: string): number
    if value == nil then
        return fallback
    end
    if type(value) ~= "number" or value ~= value or value < 0 then
        error(`{label} must be a non-negative number`, 3)
    end
    return value
end

function Rewards.normalise(config: any): Config
    local src: any = if type(config) == "table" then config else {}
    local default = RewardTypes.DEFAULT
    local list: { Milestone } = {}
    local seen: { [string]: boolean } = {}
    for index, m in ipairs(src.LikeMilestones or default.LikeMilestones) do
        if type(m.Id) ~= "string" or m.Id == "" or seen[m.Id] then
            error(`milestone #{index} needs a unique Id`, 2)
        end
        seen[m.Id] = true
        table.insert(list, {
            Id = m.Id,
            Label = if type(m.Label) == "string" then m.Label else m.Id,
            TargetLikes = nonNeg(m.TargetLikes, 0, "TargetLikes"),
            RewardCoins = nonNeg(m.RewardCoins, 0, "RewardCoins"),
        })
    end
    return {
        GroupId = nonNeg(src.GroupId, default.GroupId, "GroupId"),
        GroupChestCoins = nonNeg(src.GroupChestCoins, default.GroupChestCoins, "GroupChestCoins"),
        CooldownSeconds = nonNeg(src.CooldownSeconds, default.CooldownSeconds, "CooldownSeconds"),
        LikeMilestones = list,
    }
end

Rewards.canClaimGroupChest = RewardEval.canClaimGroupChest
Rewards.canClaimMilestone = RewardEval.canClaimMilestone

function Rewards.snapshot(
    config: Config,
    isMember: boolean,
    lastClaimAt: number?,
    now: number,
    currentLikes: number,
    claimedMap: { [string]: boolean }
): any
    local ok, _, remaining = RewardEval.canClaimGroupChest(config, isMember, lastClaimAt, now)
    local milestones: { any } = {}
    for _, m in ipairs(config.LikeMilestones) do
        local can = RewardEval.canClaimMilestone(m, currentLikes, claimedMap)
        table.insert(milestones, {
            Id = m.Id,
            Label = m.Label,
            TargetLikes = m.TargetLikes,
            RewardCoins = m.RewardCoins,
            Claimed = claimedMap[m.Id] == true,
            Claimable = can,
        })
    end
    return {
        IsMember = isMember,
        ChestCoins = config.GroupChestCoins,
        ChestClaimable = ok,
        ChestRemaining = remaining,
        Likes = currentLikes,
        Milestones = milestones,
    }
end

return Rewards
