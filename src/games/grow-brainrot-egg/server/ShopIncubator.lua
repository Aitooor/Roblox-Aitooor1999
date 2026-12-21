--!strict
-- Handles BuyTool, BuyEgg, HatchEgg, DoRebirth, and RobuxFallback prompts.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EggBulk = require(ReplicatedStorage.Games.GrowBrainrotEgg.EggBulk)
local Eggs = require(ReplicatedStorage.Games.GrowBrainrotEgg.Eggs)
local MeteorMath = require(ReplicatedStorage.Games.GrowBrainrotEgg.MeteorMath)
local Tools = require(ReplicatedStorage.Games.GrowBrainrotEgg.Tools)
local Pricing = require(ReplicatedStorage.Framework.Capability.RobuxFallback.Pricing)
local FunnelTracker = require(script.Parent.FunnelTracker)
local PlayerState = require(script.Parent.PlayerState)

local ShopIncubator = {}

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
            FunnelTracker.step(player, 4, "FirstToolUpgraded")
        end
        PlayerState.sync(player)
    end)

    remotes.BuyEgg.OnServerEvent:Connect(function(player: Player, eggId: any, quoted: any, qty: any)
        local egg = if type(eggId) == "string" then Eggs.byId(eggId) else nil
        local count = EggBulk.normalizeQty(qty)
        if not egg or not count then
            return
        end
        local p = PlayerState.get(player)
        local price = Eggs.quote(egg, workspace:GetServerTimeNow())
        if quoted ~= nil and price ~= quoted then
            return
        end
        local total = EggBulk.totalCost(price, count)
        if p.coins < total then
            promptRobux(player, egg.id, egg.nameKey, total)
            return
        end
        p.coins -= total
        p.eggs[egg.id] = (p.eggs[egg.id] or 0) + count
        PlayerState.sync(player)
    end)

    require(script.Parent.Hatching)(remotes)
    remotes.DoRebirth.OnServerEvent:Connect(function(player: Player)
        local p = PlayerState.get(player)
        local cost = MeteorMath.rebirthCost(p.rebirths)
        if p.coins < cost then
            promptRobux(player, "skip_rebirth", "rebirth", cost)
            return
        end
        p.coins, p.rebirths, p.creatures = 75, p.rebirths + 1, {}
        require(script.Parent.CreatureSpawn).refresh(player, p.creatures)
        p.eggs.crystal_egg = (p.eggs.crystal_egg or 0) + 1
        FunnelTracker.step(player, 5, "FirstRebirth")
        PlayerState.sync(player)
    end)
end

return ShopIncubator
