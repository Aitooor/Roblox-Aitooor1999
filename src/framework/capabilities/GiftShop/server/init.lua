--!strict
-- GiftShop (server): Robux gifting to another player in the server.

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Gifts = require(ReplicatedStorage.Framework.Capability.GiftShop.Gifts)
local Signal = require(ReplicatedStorage.Framework.Core.Signal)
local GiftFlow = require(script.GiftFlow)

local GiftShop = { Id = "GiftShop" }
local DEFINITION = { Folder = "GiftShop", Events = { "State", "Received" }, Functions = { "Send" } }

function GiftShop.Init(ctx: any): any
    local catalog = Gifts.normalise(ctx.Config)
    local gifted = Signal.new()
    local remotes = ctx.Remotes.server(DEFINITION)
    local flow = GiftFlow.create({
        catalog = catalog,
        economy = ctx.get("Economy"),
        gifted = gifted,
        stateEvent = remotes.State :: RemoteEvent,
        receivedEvent = remotes.Received :: RemoteEvent,
    })

    local sendFunction = remotes.Send :: RemoteFunction
    sendFunction.OnServerInvoke = function(player: Player, recipientId: any, giftId: any): (boolean, string?)
        if type(recipientId) ~= "number" or type(giftId) ~= "string" then
            return false, "Invalid gift"
        end
        return flow.send(player, recipientId, giftId)
    end

    MarketplaceService.PromptProductPurchaseFinished:Connect(flow.onFinished)
    Players.PlayerAdded:Connect(function()
        for _, player in ipairs(Players:GetPlayers()) do
            flow.push(player)
        end
    end)
    Players.PlayerRemoving:Connect(flow.clear)

    return { catalog = catalog, gifted = gifted, deliverGift = flow.deliverGift, push = flow.push }
end

function GiftShop.Start(_ctx: any, api: any)
    for _, player in ipairs(Players:GetPlayers()) do
        api.push(player)
    end
end

return GiftShop
