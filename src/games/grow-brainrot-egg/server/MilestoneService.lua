--!strict
-- Server-authoritative handler for claiming Collection Book milestone rewards.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CollectionRewards = require(ReplicatedStorage.Games.GrowBrainrotEgg.CollectionRewards)
local PlayerState = require(script.Parent.PlayerState)

local MilestoneService = {}

function MilestoneService.start(remotes: { [string]: RemoteEvent })
    remotes.ClaimMilestone.OnServerEvent:Connect(function(player: Player, rawCount: any)
        local count = tonumber(rawCount)
        if not count then
            return
        end
        local m = CollectionRewards.byCount(count)
        if not m then
            return
        end
        local p = PlayerState.get(player)
        if not CollectionRewards.canClaim(p.collection, p.claimedMilestones, m.count) then
            return
        end
        p.claimedMilestones[tostring(m.count)] = true
        PlayerState.addCoins(player, m.coins)
        p.eggs[m.eggId] = (p.eggs[m.eggId] or 0) + m.eggQty
        remotes.ToastMsg:FireClient(player, "★ " .. tostring(m.count) .. " Book Milestone! " .. m.label)
        PlayerState.sync(player)
    end)
end

return MilestoneService
