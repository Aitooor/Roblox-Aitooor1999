--!strict
-- Trading (server): server-authoritative 2-player coin trade sessions with atomic
-- coin swap via Economy.

local Players = game:GetService("Players")

local Session = require(game:GetService("ReplicatedStorage").Framework.Capability.Trading.Session)
local SessionStore = require(script.SessionStore)
local StateSync = require(script.StateSync)
local TradeActions = require(script.TradeActions)

local Trading = { Id = "Trading" }
local DEFINITION = { Folder = "Trading", Events = { "State" }, Functions = { "Offer", "Confirm", "Cancel" } }

function Trading.Init(ctx: any): any
    local economy = ctx.get("Economy")
    local remotes = ctx.Remotes.server(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local offerFunction = remotes.Offer :: RemoteFunction
    local confirmFunction = remotes.Confirm :: RemoteFunction
    local cancelFunction = remotes.Cancel :: RemoteFunction

    local sync = StateSync.new(economy, stateEvent)
    local store = SessionStore.new(sync)
    local actions = TradeActions.new(economy, store, sync)

    offerFunction.OnServerInvoke = function(player: Player, amount: any): (boolean, string?)
        return actions.setOffer(player, amount)
    end
    confirmFunction.OnServerInvoke = function(player: Player): (boolean, string?)
        return actions.confirm(player)
    end
    cancelFunction.OnServerInvoke = function(player: Player): (boolean, string?)
        return actions.cancel(player)
    end

    local addedConn = Players.PlayerAdded:Connect(function(player: Player)
        sync.pushIdle(player, nil)
    end)
    local removingConn = Players.PlayerRemoving:Connect(actions.onPlayerRemoving)

    return {
        start = store.start,
        offer = actions.setOffer,
        confirm = actions.confirm,
        cancel = actions.cancel,
        getSession = function(player: Player): Session.State?
            return store.get(player)
        end,
        stop = function()
            addedConn:Disconnect()
            removingConn:Disconnect()
        end,
    }
end

function Trading.Destroy(_ctx: any, api: any)
    api.stop()
end

return Trading
