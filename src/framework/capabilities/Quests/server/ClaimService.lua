--!strict
-- ClaimService: validates quest completion and grants one-time rewards.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Board = require(ReplicatedStorage.Framework.Capability.Quests.Board)

local ClaimService = {}

export type Dependencies = {
    quests: { any },
    progress: any,
    persistence: any,
    economy: any,
    claimed: any,
    push: (player: Player) -> (),
}

function ClaimService.new(deps: Dependencies): (Player, string) -> (boolean, string?)
    return function(player: Player, id: string): (boolean, string?)
        local quest = Board.find(deps.quests, id)
        if not quest then
            return false, "unknown quest"
        end

        local count = deps.progress.get(player, quest.Counter)
        local alreadyClaimed = deps.persistence.hasReward(player, Board.rewardKey(quest))
        local ok, reason = Board.canClaim(quest, count, alreadyClaimed)
        if not ok then
            return false, reason
        end

        -- Mark the reward first so a second claim can never grant coins twice.
        deps.persistence.markReward(player, Board.rewardKey(quest))
        if quest.RewardCoins > 0 then
            deps.economy.add(player, quest.RewardCoins, `quest_{quest.Id}`)
        end
        deps.claimed:fire(player, quest.Id, quest.RewardCoins)
        deps.push(player)
        return true, nil
    end
end

return ClaimService
