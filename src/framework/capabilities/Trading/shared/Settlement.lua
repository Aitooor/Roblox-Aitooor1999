--!strict
-- Precondition checks and settlement for 2-player coin trade sessions.

local Types = require("./Types")
local Validation = require("./Validation")

local Settlement = {}

function Settlement.canExecute(session: Types.State, balanceA: number, balanceB: number): (boolean, string?)
    if session.Status ~= "open" then
        return false, "trade is closed"
    end
    if not (session.ConfirmedA and session.ConfirmedB) then
        return false, "both players must confirm"
    end
    if session.OfferA == 0 and session.OfferB == 0 then
        return false, "no coins offered"
    end
    if not Validation.isWholeNonNegative(balanceA) or not Validation.isWholeNonNegative(balanceB) then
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

function Settlement.execute(session: Types.State, balanceA: number, balanceB: number): Types.ExecuteResult
    local ok, reason = Settlement.canExecute(session, balanceA, balanceB)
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

return Settlement
