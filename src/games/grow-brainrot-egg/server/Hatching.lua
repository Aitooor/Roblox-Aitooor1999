--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Brainrots = require(ReplicatedStorage.Games.GrowBrainrotEgg.Brainrots)
local Eggs = require(ReplicatedStorage.Games.GrowBrainrotEgg.Eggs)
local LocalePack = require(ReplicatedStorage.Games.GrowBrainrotEgg.LocalePack)
local MeteorMath = require(ReplicatedStorage.Games.GrowBrainrotEgg.MeteorMath)
local Mutations = require(ReplicatedStorage.Games.GrowBrainrotEgg.Mutations)
local CreatureSpawn = require(script.Parent.CreatureSpawn)
local FriendBoostService = require(script.Parent.FriendBoostService)
local FunnelTracker = require(script.Parent.FunnelTracker)
local PlayerState = require(script.Parent.PlayerState)
local QuestService = require(script.Parent.QuestService)

local inventory = require(ReplicatedStorage.Games.GrowBrainrotEgg.PetInventory)
local rng = Random.new()

return function(remotes: { [string]: RemoteEvent })
    local cooldown = setmetatable({}, { __mode = "k" })
    remotes.PetOptions.OnServerEvent:Connect(function(player: Player, value: any, flag: any)
        local p = PlayerState.get(player)
        if value == "best" and (cooldown[player] or 0) <= os.clock() then
            cooldown[player] = os.clock() + 3
            CreatureSpawn.refresh(player, p.creatures)
            remotes.ToastMsg:FireClient(player, LocalePack.t(PlayerState.locale(player), "toast_top12"))
        elseif type(value) == "boolean" and p.ownedPasses.super_magnet then
            p.autoSell = value
            PlayerState.sync(player)
        elseif value == "autoSmash" then
            p.autoSmash = if type(flag) == "boolean" then flag else not (p.autoSmash ~= false)
            PlayerState.sync(player)
        end
    end)
    remotes.HatchEgg.OnServerEvent:Connect(function(player: Player, eggId: any, essenceId: any)
        local egg = if type(eggId) == "string" then Eggs.byId(eggId) else nil
        local p = PlayerState.get(player)
        if p.hasPaidCurrency and not require(script.Parent.PurchasePolicy).randomAllowed(player) then
            remotes.ToastMsg:FireClient(player, LocalePack.t(PlayerState.locale(player), "toast_paid_random"))
            return
        end
        if not egg or (p.eggs[egg.id] or 0) <= 0 then
            return
        end
        if essenceId ~= nil then
            if type(essenceId) ~= "string" or not Mutations.byId(essenceId) or (p.essences[essenceId] or 0) < 1 then
                return
            end
            p.essences[essenceId] -= 1
        end
        local count = if p.ownedPasses.triple_hatch then math.min(3, p.eggs[egg.id]) else 1
        if egg.id == "meteor_egg" then
            p.starterEgg = false
        end
        p.eggs[egg.id] -= count
        require(ReplicatedStorage.Games.GrowBrainrotEgg.Journey).record(p, "hatch", count)
        local results = {}
        local luck = PlayerState.luck(p, FriendBoostService.count(player))
        for i = 1, count do
            local roll = MeteorMath.hatchRoll(egg, Brainrots.list(), Mutations.list(), function()
                return rng:NextNumber()
            end, luck, if i == 1 then essenceId else nil)
            local b = Brainrots.byId(roll.creatureId) or Brainrots.list()[1]
            local m = Mutations.byId(roll.mutationId) or Mutations.list()[1]
            require(script.Parent.AnalyticsHub).rareHatch(player, b, m)
            local sold = inventory(p, b, m)
            table.insert(results, { id = b.id, mutation = m.id, sold = sold })
            p.collection[b.id] = true
            if sold > 0 then
                PlayerState.addCoins(player, sold)
            elseif #p.creatures <= 12 then
                CreatureSpawn.place(player, b, m, #p.creatures)
            end
            p.passXp += 1
        end
        QuestService.record(player, "hatch_5", count)
        FunnelTracker.step(player, 3, "FirstEggHatched")
        remotes.Hatched:FireClient(player, results)
        PlayerState.sync(player)
    end)
end
