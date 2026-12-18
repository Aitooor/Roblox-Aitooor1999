--!strict
-- State transitions for open 2-player coin trade sessions.

local Types = require("./Types")
local Validation = require("./Validation")

local Lifecycle = {}

function Lifecycle.create(playerA: any, playerB: any, id: string?): Types.State
    if playerA == nil or playerB == nil then
        error("both trade participants must be non-nil", 2)
    end
    if playerA == playerB then
        error("cannot trade with self", 2)
    end
    local tradeId = if type(id) == "string" and id ~= "" then id else "trade"
    return {
        Id = tradeId,
        PlayerA = playerA,
        PlayerB = playerB,
        OfferA = 0,
        OfferB = 0,
        ConfirmedA = false,
        ConfirmedB = false,
        Status = "open",
    }
end

function Lifecycle.setOffer(session: Types.State, player: any, amount: number): (boolean, string?)
    local side, err = Validation.requireOpenParticipant(session, player)
    if side == nil then
        return false, err
    end
    if not Validation.isWholeNonNegative(amount) then
        return false, "offer must be a non-negative whole number"
    end
    if side == "A" then
        session.OfferA = amount
    else
        session.OfferB = amount
    end
    -- Changing either offer invalidates both confirmations to prevent last-second swaps.
    session.ConfirmedA = false
    session.ConfirmedB = false
    return true, nil
end

function Lifecycle.confirm(session: Types.State, player: any): (boolean, string?)
    local side, err = Validation.requireOpenParticipant(session, player)
    if side == nil then
        return false, err
    end
    if side == "A" then
        session.ConfirmedA = true
    else
        session.ConfirmedB = true
    end
    return true, nil
end

function Lifecycle.cancel(session: Types.State, player: any?): (boolean, string?)
    if session.Status ~= "open" then
        return false, "trade is closed"
    end
    if player ~= nil and Validation.sideOf(session, player) == nil then
        return false, "not a trade participant"
    end
    session.Status = "cancelled"
    session.ConfirmedA = false
    session.ConfirmedB = false
    return true, nil
end

return Lifecycle
