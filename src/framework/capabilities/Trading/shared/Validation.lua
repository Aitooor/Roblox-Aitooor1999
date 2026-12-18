--!strict
-- Pure validation helpers for 2-player coin trade sessions.

local Types = require("./Types")

local Validation = {}

function Validation.isWholeNonNegative(value: any): boolean
    return type(value) == "number" and value == value and value >= 0 and value % 1 == 0 and value < math.huge
end

function Validation.sideOf(session: Types.State, player: any): "A" | "B" | nil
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

function Validation.requireOpenParticipant(session: Types.State, player: any): ("A" | "B" | nil, string?)
    if session.Status ~= "open" then
        return nil, "trade is closed"
    end
    local side = Validation.sideOf(session, player)
    if side == nil then
        return nil, "not a trade participant"
    end
    return side, nil
end

return Validation
