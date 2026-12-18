--!strict
-- Claim: validates and grants one-time collection milestone rewards.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Index = require(ReplicatedStorage.Framework.Capability.CollectionBook.Index)

local Claim = {}

function Claim.new(
    config: any,
    economy: any,
    maps: (Player) -> ({ [string]: boolean }, { [string]: boolean }),
    push: (Player) -> ()
)
    return function(player: Player, id: string): (boolean, string?)
        local milestone = Index.findMilestone(config, id)
        if not milestone then
            return false, "unknown milestone"
        end
        local found, claimed = maps(player)
        local count = Index.completion(config, found).Discovered
        local ok, reason = Index.canClaimMilestone(milestone, count, claimed)
        if not ok then
            return false, reason
        end
        claimed[milestone.Id] = true
        if milestone.RewardCoins > 0 then
            economy.add(player, milestone.RewardCoins, "collection_milestone")
        end
        push(player)
        return true, nil
    end
end

return Claim
