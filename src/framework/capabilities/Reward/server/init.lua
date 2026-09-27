--!strict
-- Reward (server): grants each milestone's reward once, through Economy. The profile
-- records the reward id, so a replayed milestone cannot pay twice.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Rewards = require(ReplicatedStorage.Framework.Capabilities.Reward.Rewards)
local Schema = require(ReplicatedStorage.Framework.Capabilities.Persistence.Schema)

local Reward = { Id = "Reward" }
local DEFAULT_TABLE: Rewards.Table = { [1] = { coins = 10 }, [10] = { coins = 50 } }

function Reward.Init(ctx: any): any
    local persistence = ctx.get("Persistence")
    local economy = ctx.get("Economy")
    local progress = ctx.get("Progress")

    local settings: any = {}
    if type(ctx.Config) == "table" and type(ctx.Config.Reward) == "table" then
        settings = ctx.Config.Reward
    end
    local table_: Rewards.Table = if type(settings.Table) == "table" then settings.Table else DEFAULT_TABLE

    progress.crossed:connect(function(player: Player, _counter: string, threshold: number)
        for _, reward in ipairs(Rewards.forMilestones({ threshold }, table_)) do
            if not Schema.hasReward(persistence.get(player), reward.id) then
                persistence.markReward(player, reward.id)
                economy.add(player, reward.coins, reward.id)
            end
        end
    end)

    return { table = table_ }
end

return Reward
