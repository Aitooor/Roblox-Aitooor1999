--!strict
-- Handles BuyTool, BuyEgg, HatchEgg, DoRebirth, and RobuxFallback prompts.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EggBulk = require(ReplicatedStorage.Games.GrowBrainrotEgg.EggBulk)
local Eggs = require(ReplicatedStorage.Games.GrowBrainrotEgg.Eggs)
local LocalePack = require(ReplicatedStorage.Games.GrowBrainrotEgg.LocalePack)
local Tools = require(ReplicatedStorage.Games.GrowBrainrotEgg.Tools)
local Offers = require(script.Parent.FallbackOffers)
local FunnelTracker = require(script.Parent.FunnelTracker)
local PlayerState = require(script.Parent.PlayerState)

local ShopIncubator = {}

function ShopIncubator.start(remotes: { [string]: RemoteEvent })
    local function promptRobux(player: Player, itemId: string, label: string, cost: number)
        Offers.send(player, remotes, itemId, label, cost)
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
            require(script.Parent.AnalyticsHub).coinSink(player, tool.cost, p.coins, nil, tool.id)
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
        if p.hasPaidCurrency and not require(script.Parent.PurchasePolicy).randomAllowed(player) then
            remotes.ToastMsg:FireClient(player, LocalePack.t(PlayerState.locale(player), "toast_paid_random"))
            return
        end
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
        require(script.Parent.AnalyticsHub).coinSink(player, total, p.coins, nil, egg.id)
        p.eggs[egg.id] = (p.eggs[egg.id] or 0) + count
        PlayerState.sync(player)
    end)

    require(script.Parent.Hatching)(remotes)
    require(script.Parent.ConfirmAction).start(remotes)
end

return ShopIncubator
