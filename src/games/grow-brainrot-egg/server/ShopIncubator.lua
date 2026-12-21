--!strict
-- Handles BuyTool, BuyEgg, HatchEgg, DoRebirth, and RobuxFallback prompts.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Brainrots = require(ReplicatedStorage.Games.GrowBrainrotEgg.Brainrots)
local Eggs = require(ReplicatedStorage.Games.GrowBrainrotEgg.Eggs)
local MeteorMath = require(ReplicatedStorage.Games.GrowBrainrotEgg.MeteorMath)
local Mutations = require(ReplicatedStorage.Games.GrowBrainrotEgg.Mutations)
local Tools = require(ReplicatedStorage.Games.GrowBrainrotEgg.Tools)
local Pricing = require(ReplicatedStorage.Framework.Capability.RobuxFallback.Pricing)
local CreatureSpawn = require(script.Parent.CreatureSpawn)
local PlayerState = require(script.Parent.PlayerState)

local ShopIncubator = {}
local rng = Random.new()

function ShopIncubator.start(remotes: { [string]: RemoteEvent })
    local function promptRobux(player: Player, itemId: string, label: string, cost: number)
        remotes.RobuxPrompt:FireClient(player, {
            itemId = itemId,
            label = label,
            coinCost = cost,
            robuxPrice = Pricing.suggestRobux(cost, 12, 1.2),
        })
    end

    remotes.BuyTool.OnServerEvent:Connect(function(player: Player, toolId: any)
        local tool = if type(toolId) == "string" then Tools.byId(toolId) else nil
        if not tool then
            return
        end
        local p = PlayerState.get(player)
        if p.ownedTools[tool.id] then
            p.equippedTool = tool.id
        elseif p.coins < tool.cost then
            promptRobux(player, tool.id, tool.nameKey, tool.cost)
            return
        else
            p.coins -= tool.cost
            p.ownedTools[tool.id] = true
            p.equippedTool = tool.id
        end
        PlayerState.sync(player)
    end)

    remotes.BuyEgg.OnServerEvent:Connect(function(player: Player, eggId: any)
        local egg = if type(eggId) == "string" then Eggs.byId(eggId) else nil
        if not egg then
            return
        end
        local p = PlayerState.get(player)
        if p.coins < egg.cost then
            promptRobux(player, egg.id, egg.nameKey, egg.cost)
            return
        end
        p.coins -= egg.cost
        p.eggs[egg.id] = (p.eggs[egg.id] or 0) + 1
        PlayerState.sync(player)
    end)

    remotes.HatchEgg.OnServerEvent:Connect(function(player: Player, eggId: any)
        local egg = if type(eggId) == "string" then Eggs.byId(eggId) else nil
        local p = PlayerState.get(player)
        if not egg or (p.eggs[egg.id] or 0) <= 0 then
            return
        end
        p.eggs[egg.id] -= 1
        local roll = MeteorMath.hatchRoll(egg, Brainrots.list(), Mutations.list(), function()
            return rng:NextNumber()
        end, 1, nil)
        local b = Brainrots.byId(roll.creatureId) or Brainrots.list()[1]
        local m = Mutations.byId(roll.mutationId) or Mutations.list()[1]
        table.insert(p.creatures, { creatureId = b.id, mutationId = m.id, baseCps = b.baseCps * m.mult })
        p.collection[b.id] = true
        CreatureSpawn.place(player, b, m, #p.creatures)
        PlayerState.sync(player)
    end)

    remotes.DoRebirth.OnServerEvent:Connect(function(player: Player)
        local p = PlayerState.get(player)
        local cost = MeteorMath.rebirthCost(p.rebirths)
        if p.coins < cost then
            promptRobux(player, "skip_rebirth", "rebirth", cost)
            return
        end
        p.coins, p.rebirths, p.creatures = 75, p.rebirths + 1, {}
        p.eggs.crystal_egg = (p.eggs.crystal_egg or 0) + 1
        PlayerState.sync(player)
    end)
end

return ShopIncubator
