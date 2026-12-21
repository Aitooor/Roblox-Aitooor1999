--!strict
-- Server-authoritative Brainrot Fusion Machine (3 identical -> next mutation tier).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Brainrots = require(ReplicatedStorage.Games.GrowBrainrotEgg.Brainrots)
local FusionRules = require(ReplicatedStorage.Games.GrowBrainrotEgg.FusionRules)
local Mutations = require(ReplicatedStorage.Games.GrowBrainrotEgg.Mutations)
local CreatureSpawn = require(script.Parent.CreatureSpawn)
local PlayerState = require(script.Parent.PlayerState)
local PlayerTypes = require(script.Parent.PlayerTypes)
local QuestService = require(script.Parent.QuestService)

local FusionService = {}

function FusionService.start(remotes: { [string]: RemoteEvent }, announceFn: ((string, string, string) -> ())?)
    remotes.FuseCreature.OnServerEvent:Connect(function(player: Player, creatureId: any, mutationId: any)
        if type(creatureId) ~= "string" or type(mutationId) ~= "string" then
            return
        end
        local b = Brainrots.byId(creatureId)
        local nextMutId = FusionRules.nextMutation(mutationId)
        local nextMut = if nextMutId then Mutations.byId(nextMutId) else nil
        if not b or not nextMut then
            return
        end
        local p = PlayerState.get(player)
        local ok, nextList, upgraded = FusionRules.apply(p.creatures, b.id, mutationId, b.baseCps, nextMut.mult)
        if not ok or not upgraded then
            return
        end
        p.creatures = nextList :: { PlayerTypes.CreatureEntry }
        require(ReplicatedStorage.Games.GrowBrainrotEgg.Journey).record(p, "fusion")
        CreatureSpawn.refresh(player, p.creatures)
        QuestService.record(player, "fuse_1", 1)
        remotes.ToastMsg:FireClient(player, string.format("★ Fused %s (%s)!", b.name, string.upper(nextMut.id)))
        if announceFn and FusionRules.isAnnouncementTier(nextMut.id) then
            announceFn(
                "mythic",
                string.upper(nextMut.id) .. " FUSION!",
                player.DisplayName .. " fused " .. b.name .. "!"
            )
        end
        PlayerState.sync(player)
    end)
end

return FusionService
