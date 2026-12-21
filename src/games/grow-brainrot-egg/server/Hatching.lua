--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Brainrots = require(ReplicatedStorage.Games.GrowBrainrotEgg.Brainrots)
local Eggs = require(ReplicatedStorage.Games.GrowBrainrotEgg.Eggs)
local MeteorMath = require(ReplicatedStorage.Games.GrowBrainrotEgg.MeteorMath)
local Mutations = require(ReplicatedStorage.Games.GrowBrainrotEgg.Mutations)
local CreatureSpawn = require(script.Parent.CreatureSpawn)
local PlayerState = require(script.Parent.PlayerState)

local rng = Random.new()

return function(remotes: { [string]: RemoteEvent })
    remotes.HatchEgg.OnServerEvent:Connect(function(player: Player, eggId: any, essenceId: any)
        local egg = if type(eggId) == "string" then Eggs.byId(eggId) else nil
        local p = PlayerState.get(player)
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
        p.eggs[egg.id] -= count
        local results = {}
        for i = 1, count do
            local roll = MeteorMath.hatchRoll(egg, Brainrots.list(), Mutations.list(), function()
                return rng:NextNumber()
            end, PlayerState.luck(p), if i == 1 then essenceId else nil)
            local b = Brainrots.byId(roll.creatureId) or Brainrots.list()[1]
            local m = Mutations.byId(roll.mutationId) or Mutations.list()[1]
            table.insert(p.creatures, { creatureId = b.id, mutationId = m.id, baseCps = b.baseCps * m.mult })
            table.insert(results, { id = b.id, mutation = m.id })
            p.collection[b.id] = true
            if #p.creatures <= 12 then
                CreatureSpawn.place(player, b, m, #p.creatures)
            end
            p.passXp += 1
        end
        remotes.Hatched:FireClient(player, results)
        PlayerState.sync(player)
    end)
end
