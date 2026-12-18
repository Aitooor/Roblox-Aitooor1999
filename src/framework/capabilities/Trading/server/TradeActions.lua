--!strict
-- TradeActions: handles offer updates, confirmations, cancellations, and disconnects.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Session = require(ReplicatedStorage.Framework.Capability.Trading.Session)
local SessionStore = require(script.Parent.SessionStore)
local Settlement = require(script.Parent.Settlement)
local StateSync = require(script.Parent.StateSync)

local TradeActions = {}

export type Actions = {
    setOffer: (player: Player, amount: any) -> (boolean, string?),
    confirm: (player: Player) -> (boolean, string?),
    cancel: (player: Player) -> (boolean, string?),
    onPlayerRemoving: (player: Player) -> (),
}

function TradeActions.new(economy: any, store: SessionStore.Store, sync: StateSync.Controller): Actions
    local function setOffer(player: Player, amount: any): (boolean, string?)
        local session = store.get(player)
        if not session then
            return false, "no active trade"
        end
        if type(amount) ~= "number" or amount ~= amount or amount < 0 or amount % 1 ~= 0 then
            return false, "offer must be a non-negative whole number"
        end
        if economy.get(player) < amount then
            return false, "insufficient coins"
        end
        local ok, reason = Session.setOffer(session, player, amount)
        if not ok then
            return false, reason
        end
        sync.pushSession(session, nil)
        return true, nil
    end

    local function confirm(player: Player): (boolean, string?)
        local session = store.get(player)
        if not session then
            return false, "no active trade"
        end
        local ok, reason = Session.confirm(session, player)
        if not ok then
            return false, reason
        end
        if session.ConfirmedA and session.ConfirmedB then
            return Settlement.execute(session, economy, store, sync)
        end
        sync.pushSession(session, nil)
        return true, nil
    end

    local function cancel(player: Player): (boolean, string?)
        local session = store.get(player)
        if not session then
            return false, "no active trade"
        end
        local ok, reason = Session.cancel(session, player)
        if not ok then
            return false, reason
        end
        store.clear(session)
        sync.pushSession(session, "Trade cancelled")
        return true, nil
    end

    local function onPlayerRemoving(player: Player)
        local session = store.get(player)
        if session then
            Session.cancel(session, player)
            store.clear(session)
            sync.pushSession(session, "Partner left")
        end
    end

    return {
        setOffer = setOffer,
        confirm = confirm,
        cancel = cancel,
        onPlayerRemoving = onPlayerRemoving,
    }
end

return TradeActions
