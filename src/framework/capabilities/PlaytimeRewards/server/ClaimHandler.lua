--!strict
-- Validates and processes playtime gift claims via Persistence + Economy.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Gifts = require(ReplicatedStorage.Framework.Capability.PlaytimeRewards.Gifts)
local StateTracker = require(script.Parent.StateTracker)

local ClaimHandler = {}

function ClaimHandler.new(
    gifts: { any },
    persistence: any,
    economy: any,
    tracker: StateTracker.Tracker
): (Player, any) -> (boolean, string?, number)
    return function(player: Player, giftId: any): (boolean, string?, number)
        if type(giftId) ~= "string" or giftId == "" then
            return false, "invalid gift id", 0
        end
        local gift = Gifts.find(gifts, giftId)
        if not gift then
            return false, "unknown gift", 0
        end
        local key = tracker.rewardKey(gift.Id)
        if persistence.hasReward(player, key) then
            return false, "already claimed", 0
        end
        local elapsed = tracker.elapsedFor(player)
        if not Gifts.isUnlocked(elapsed, gift) then
            return false, "not unlocked yet", 0
        end

        -- Mark claimed before paying coins so a crash cannot double-pay.
        persistence.markReward(player, key)
        economy.add(player, gift.Coins, "playtime_reward")
        tracker.invalidate(player)
        tracker.push(player)
        return true, nil, gift.Coins
    end
end

return ClaimHandler
