--!strict
-- RobuxStore (server): plug-and-play Robux microtransactions, gamepasses, and perks.

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Catalog = require(ReplicatedStorage.Framework.Capability.RobuxStore.Catalog)
local Signal = require(ReplicatedStorage.Framework.Core.Signal)
local PurchaseFlow = require(script.PurchaseFlow)

local RobuxStore = { Id = "RobuxStore" }
local DEFINITION = { Folder = "RobuxStore", Events = { "State", "Purchased" }, Functions = { "Buy" } }

function RobuxStore.Init(ctx: any): any
    local economy = ctx.get("Economy")
    local catalog = Catalog.normalise(ctx.Config)
    local purchasedSignal = Signal.new()

    local remotes = ctx.Remotes.server(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local purchasedEvent = remotes.Purchased :: RemoteEvent
    local buyFunction = remotes.Buy :: RemoteFunction

    local flow = PurchaseFlow.create({
        catalog = catalog,
        economy = economy,
        stateEvent = stateEvent,
        purchasedEvent = purchasedEvent,
        purchasedSignal = purchasedSignal,
    })

    buyFunction.OnServerInvoke = function(player: Player, id: any): (boolean, string?)
        if type(id) ~= "string" then
            return false, "Invalid item id"
        end
        return flow.buy(player, id)
    end

    MarketplaceService.PromptGamePassPurchaseFinished:Connect(
        function(player: Player, passId: number, purchased: boolean)
            if not purchased then
                return
            end
            local item = Catalog.findByPassId(catalog, passId)
            if item then
                flow.grantItem(player, item)
            end
        end
    )

    Players.PlayerAdded:Connect(function(player: Player)
        flow.push(player)
    end)

    Players.PlayerRemoving:Connect(function(player: Player)
        flow.clear(player)
    end)

    return {
        catalog = catalog,
        purchased = purchasedSignal,
        grantItem = flow.grantItem,
        hasPerk = flow.hasPerk,
        ownsPass = flow.ownsPass,
        push = flow.push,
        setMonetization = flow.setMonetization,
    }
end

function RobuxStore.Start(ctx: any, api: any)
    local monetization = ctx.get("Monetization")
    if monetization then
        api.setMonetization(monetization)
    end
    for _, player in ipairs(Players:GetPlayers()) do
        api.push(player)
    end
end

return RobuxStore
