--!strict
-- Pure 2-player coin trade state machine. No Roblox API.

local Session = {}

export type Status = "open" | "executed" | "cancelled"

export type State = {
    Id: string,
    PlayerA: any,
    PlayerB: any,
    OfferA: number,
    OfferB: number,
    ConfirmedA: boolean,
    ConfirmedB: boolean,
    Status: Status,
}

export type ExecuteResult = {
    Ok: boolean,
    Reason: string?,
    DeltaA: number,
    DeltaB: number,
}

local function isWholeNonNegative(value: any): boolean
    return type(value) == "number" and value == value and value >= 0 and value % 1 == 0 and value < math.huge
end

local function sideOf(session: State, player: any): "A" | "B" | nil
    if player == nil then
        return nil
    end
    if player == session.PlayerA then
        return "A"
    end
    if player == session.PlayerB then
        return "B"
    end
    return nil
end

function Session.create(playerA: any, playerB: any, id: string?): State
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

function Session.setOffer(session: State, player: any, amount: number): (boolean, string?)
    if session.Status ~= "open" then
        return false, "trade is closed"
    end
    local side = sideOf(session, player)
    if side == nil then
        return false, "not a trade participant"
    end
    if not isWholeNonNegative(amount) then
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

function Session.confirm(session: State, player: any): (boolean, string?)
    if session.Status ~= "open" then
        return false, "trade is closed"
    end
    local side = sideOf(session, player)
    if side == nil then
        return false, "not a trade participant"
    end
    if side == "A" then
        session.ConfirmedA = true
    else
        session.ConfirmedB = true
    end
    return true, nil
end

function Session.cancel(session: State, player: any?): (boolean, string?)
    if session.Status ~= "open" then
        return false, "trade is closed"
    end
    if player ~= nil and sideOf(session, player) == nil then
        return false, "not a trade participant"
    end
    session.Status = "cancelled"
    session.ConfirmedA = false
    session.ConfirmedB = false
    return true, nil
end

function Session.canExecute(session: State, balanceA: number, balanceB: number): (boolean, string?)
    if session.Status ~= "open" then
        return false, "trade is closed"
    end
    if not (session.ConfirmedA and session.ConfirmedB) then
        return false, "both players must confirm"
    end
    if session.OfferA == 0 and session.OfferB == 0 then
        return false, "no coins offered"
    end
    if not isWholeNonNegative(balanceA) or not isWholeNonNegative(balanceB) then
        return false, "invalid player balance"
    end
    if balanceA < session.OfferA then
        return false, "insufficient coins for player A"
    end
    if balanceB < session.OfferB then
        return false, "insufficient coins for player B"
    end
    return true, nil
end

function Session.execute(session: State, balanceA: number, balanceB: number): ExecuteResult
    local ok, reason = Session.canExecute(session, balanceA, balanceB)
    if not ok then
        return {
            Ok = false,
            Reason = reason,
            DeltaA = 0,
            DeltaB = 0,
        }
    end
    session.Status = "executed"
    return {
        Ok = true,
        Reason = nil,
        DeltaA = session.OfferB - session.OfferA,
        DeltaB = session.OfferA - session.OfferB,
    }
end

return Session
