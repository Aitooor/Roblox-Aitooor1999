--!strict
-- SeasonPass server reward claim validation, persistence, and economy payout.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tiers = require(ReplicatedStorage.Framework.Capability.SeasonPass.Tiers)

export type ClaimDeps = {
    tiers: { any },
    counter: string,
    persistence: any,
    progress: any,
    economy: any,
    push: (Player) -> (),
}

local ClaimHandler = {}

function ClaimHandler.claim(deps: ClaimDeps, player: Player, tierId: any): (boolean, string?, number)
    if type(tierId) ~= "string" then
        return false, "invalid tier id", 0
    end
    local tier = Tiers.find(deps.tiers, tierId)
    if not tier then
        return false, "unknown tier", 0
    end

    local key = Tiers.rewardKey(tier)
    if deps.persistence.hasReward(player, key) then
        return false, "already claimed", 0
    end

    local xp = deps.progress.get(player, deps.counter)
    if not Tiers.canClaim(tier, xp, false) then
        return false, "tier locked", 0
    end

    deps.persistence.markReward(player, key)
    if tier.RewardCoins > 0 then
        deps.economy.add(player, tier.RewardCoins, "season_pass")
    end
    deps.push(player)
    return true, nil, tier.RewardCoins
end

return ClaimHandler
