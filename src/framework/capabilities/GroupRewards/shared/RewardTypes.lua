--!strict
-- Pure group-reward types and defaults. No Roblox API.

export type Milestone = { Id: string, Label: string, TargetLikes: number, RewardCoins: number }

export type Config = {
    GroupId: number,
    GroupChestCoins: number,
    CooldownSeconds: number,
    LikeMilestones: { Milestone },
}

local RewardTypes = {}

RewardTypes.DEFAULT = {
    GroupId = 0,
    GroupChestCoins = 500,
    CooldownSeconds = 86400,
    LikeMilestones = {
        { Id = "likes_100", Label = "100 Likes", TargetLikes = 100, RewardCoins = 100 },
        { Id = "likes_500", Label = "500 Likes", TargetLikes = 500, RewardCoins = 300 },
        { Id = "likes_1000", Label = "1000 Likes", TargetLikes = 1000, RewardCoins = 750 },
    },
} :: Config

return RewardTypes
