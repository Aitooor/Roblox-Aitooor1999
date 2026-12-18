--!strict
-- Settlement: atomically executes a mutually confirmed trade via Economy.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Session = require(ReplicatedStorage.Framework.Capability.Trading.Session)
local SessionStore = require(script.Parent.SessionStore)
local StateSync = require(script.Parent.StateSync)

local Settlement = {}

function Settlement.execute(
    session: Session.State,
    economy: any,
    store: SessionStore.Store,
    sync: StateSync.Controller
): (boolean, string?)
    local playerA = session.PlayerA :: Player
    local playerB = session.PlayerB :: Player
    local balA = economy.get(playerA)
    local balB = economy.get(playerB)
    local result = Session.execute(session, balA, balB)
    if not result.Ok then
        session.ConfirmedA = false
        session.ConfirmedB = false
        sync.pushSession(session, result.Reason)
        return false, result.Reason
    end

    if result.DeltaA ~= 0 then
        economy.add(playerA, result.DeltaA, "trade")
    end
    if result.DeltaB ~= 0 then
        economy.add(playerB, result.DeltaB, "trade")
    end
    store.clear(session)
    sync.pushSession(session, "Trade completed")
    return true, nil
end

return Settlement
