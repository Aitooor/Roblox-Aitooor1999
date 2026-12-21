--!strict
-- Tracks how many Roblox friends each player currently shares the server with.

local Players = game:GetService("Players")

local FriendBoostService = {}

local counts: { [Player]: number } = {}
local started = false

local function refreshPlayer(player: Player, excluded: Player?)
    if player == excluded then
        return
    end
    local total = 0
    for _, other in ipairs(Players:GetPlayers()) do
        if other ~= player and other ~= excluded then
            local ok, isFriend = pcall(player.IsFriendsWith, player, other.UserId)
            if ok and isFriend then
                total += 1
            end
        end
    end
    if player.Parent == Players then
        counts[player] = total
        player:SetAttribute("FriendsInServer", total)
    end
end

local function refreshAll(excluded: Player?)
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= excluded then
            task.spawn(refreshPlayer, player, excluded)
        end
    end
end

function FriendBoostService.start()
    if started then
        return
    end
    started = true
    Players.PlayerAdded:Connect(function()
        refreshAll(nil)
    end)
    Players.PlayerRemoving:Connect(function(player: Player)
        counts[player] = nil
        refreshAll(player)
    end)
    refreshAll(nil)
end

function FriendBoostService.count(player: Player): number
    return counts[player] or 0
end

return FriendBoostService
