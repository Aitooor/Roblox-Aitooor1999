--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CollectionRewards = require(ReplicatedStorage.Games.GrowBrainrotEgg.CollectionRewards)
local EnchantRules = require(ReplicatedStorage.Games.GrowBrainrotEgg.EnchantRules)
local FriendBoost = require(ReplicatedStorage.Games.GrowBrainrotEgg.FriendBoost)
local MeteorMath = require(ReplicatedStorage.Games.GrowBrainrotEgg.MeteorMath)
local PlayerTypes = require(script.Parent.PlayerTypes)
type Profile = PlayerTypes.Profile
local PlayerRates = {}

function PlayerRates.luck(p: Profile, friendCount: number?): number
    local base = if p.ownedPasses.x4_luck then 4 elseif p.ownedPasses.x2_luck then 2 else 1
    local boost = if os.time() < p.luckBoostUntil then 10 else 1
    local mult = CollectionRewards.luckMultiplier(p.claimedMilestones) * EnchantRules.luckMult(p.toolEnchant)
    return base * boost * mult * FriendBoost.luckMultiplier(friendCount or 0)
end

function PlayerRates.cpsOf(p: Profile, friendCount: number?): number
    local total = 0
    for _, c in ipairs(p.creatures) do
        total += MeteorMath.creatureCps(c.baseCps, 1, p.rebirths)
    end
    local mult = if p.ownedPasses.x2_coins then 2 else 1
    if p.ownedPasses.vip then
        mult *= 1.5
    end
    if os.time() < p.megaUntil then
        mult *= 10
    elseif os.time() < p.coinBoostUntil then
        mult *= 5
    end
    return math.floor(
        total * mult * EnchantRules.coinMult(p.toolEnchant) * FriendBoost.coinMultiplier(friendCount or 0)
    )
end

return PlayerRates
