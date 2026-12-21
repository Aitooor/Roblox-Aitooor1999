--!strict
-- Server-authoritative claim handler for permanent Mastery / Achievement rewards.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MasteryCatalog = require(ReplicatedStorage.Games.GrowBrainrotEgg.MasteryCatalog)
local PlayerState = require(script.Parent.PlayerState)

local MasteryService = {}

function MasteryService.start(remotes: { [string]: RemoteEvent }, announceFn: ((string, string, string) -> ())?)
    remotes.ClaimMastery.OnServerEvent:Connect(function(player: Player, masteryId: any)
        if type(masteryId) ~= "string" then
            return
        end
        local spec = MasteryCatalog.byId(masteryId)
        if not spec then
            return
        end
        local p: any = PlayerState.get(player)
        if type(p.claimedMastery) ~= "table" then
            p.claimedMastery = {}
        end
        if not MasteryCatalog.canClaim(p, masteryId) then
            return
        end
        p.claimedMastery[masteryId] = true
        local reward = spec.reward
        if reward.coins and reward.coins > 0 then
            PlayerState.addCoins(player, reward.coins)
        end
        if reward.eggId and reward.eggCount and reward.eggCount > 0 then
            p.eggs[reward.eggId] = (p.eggs[reward.eggId] or 0) + reward.eggCount
        end
        if reward.spins and reward.spins > 0 then
            p.freeSpins = (p.freeSpins or 0) + reward.spins
        end
        remotes.ToastMsg:FireClient(player, "★ Mastery Claimed: " .. spec.label .. "!")
        if masteryId == "rebirth_5" then
            local msg = `{player.DisplayName} mastered {spec.label}!`
            if announceFn then
                announceFn("legendary", "MASTERY!", msg)
            elseif remotes.GlobalAnnounce then
                remotes.GlobalAnnounce:FireAllClients("legendary", "MASTERY!", msg)
            end
        end
        PlayerState.sync(player)
    end)
end

return MasteryService
