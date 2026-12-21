--!strict
-- Pure math helpers for the Viral Friend Boost bonus in Grow a Brainrot Egg.

local FriendBoost = {}

FriendBoost.MAX_FRIENDS = 5
local COIN_PER_FRIEND = 0.10
local LUCK_PER_FRIEND = 0.05

local function clampCount(count: number): number
    return math.min(FriendBoost.MAX_FRIENDS, math.max(0, math.floor(count)))
end

function FriendBoost.coinMultiplier(count: number): number
    return 1 + clampCount(count) * COIN_PER_FRIEND
end

function FriendBoost.luckMultiplier(count: number): number
    return 1 + clampCount(count) * LUCK_PER_FRIEND
end

function FriendBoost.label(count: number): string
    local clamped = clampCount(count)
    if clamped == 0 then
        return ""
    end
    return string.format("+%d%% Coins", clamped * 10)
end

return FriendBoost
