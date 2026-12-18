--!strict
-- FlashSale (server): rotating server-wide limited-stock flash deals.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Deals = require(ReplicatedStorage.Framework.Capability.FlashSale.Deals)
local Signal = require(ReplicatedStorage.Framework.Core.Signal)
local SaleService = require(script.SaleService)

local FlashSale = { Id = "FlashSale" }
local DEFINITION = { Folder = "FlashSale", Events = { "State", "Purchased" }, Functions = { "Buy" } }

function FlashSale.Init(ctx: any): any
    local economy = ctx.get("Economy")
    local deals = Deals.normalise(ctx.Config)
    local purchased = Signal.new()

    local remotes = ctx.Remotes.server(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local purchasedEvent = remotes.Purchased :: RemoteEvent
    local buyFunction = remotes.Buy :: RemoteFunction

    local state: SaleService.State = {
        deals = deals,
        economy = economy,
        purchased = purchased,
        stateEvent = stateEvent,
        purchasedEvent = purchasedEvent,
        elapsed = 0,
        windowIndex = 0,
        remainingStock = 0,
        boughtByUser = {},
    }
    SaleService.syncWindow(state)

    buyFunction.OnServerInvoke = function(player: Player): (boolean, string?)
        return SaleService.buy(state, player)
    end

    return {
        state = state,
        purchased = purchased,
        running = false,
        connections = {} :: { RBXScriptConnection },
        currentDeal = function(): Deals.DealWindow?
            return Deals.activeDeal(state.deals, state.elapsed)
        end,
        buy = function(player: Player): (boolean, string?)
            return SaleService.buy(state, player)
        end,
    }
end

function FlashSale.Start(_ctx: any, api: any)
    local state: SaleService.State = api.state
    api.running = true

    table.insert(
        api.connections,
        Players.PlayerAdded:Connect(function(player: Player)
            state.stateEvent:FireClient(player, SaleService.snapshotFor(state, player))
        end)
    )
    table.insert(
        api.connections,
        state.economy.changed:connect(function(player: Player)
            state.stateEvent:FireClient(player, SaleService.snapshotFor(state, player))
        end)
    )

    SaleService.broadcast(state)

    task.spawn(function()
        while api.running do
            local dt = task.wait(1)
            if not api.running then
                break
            end
            state.elapsed += dt
            SaleService.syncWindow(state)
            SaleService.broadcast(state)
        end
    end)
end

function FlashSale.Destroy(_ctx: any, api: any)
    api.running = false
    for _, conn in ipairs(api.connections) do
        conn:Disconnect()
    end
    api.connections = {}
end

return FlashSale
