--!strict
-- Pure zone gate maths: normalises configured gates, checks unlock eligibility,
-- and provides stable persistence keys.

local GateNormaliser = require("./GateNormaliser")
local GateTypes = require("./GateTypes")

local Gates = {}

export type Gate = GateTypes.Gate

function Gates.normalise(config: any): { Gate }
    return GateNormaliser.normalise(config)
end

function Gates.find(gates: { Gate }, id: string): Gate?
    for _, gate in ipairs(gates) do
        if gate.Id == id then
            return gate
        end
    end
    return nil
end

function Gates.unlockKey(gate: Gate): string
    return `zone_unlocked_{gate.Id}`
end

function Gates.canUnlock(gate: Gate, unlocked: boolean, balance: number): (boolean, string?)
    if unlocked then
        return false, "already unlocked"
    end
    if type(balance) ~= "number" or balance ~= balance or balance < gate.Cost then
        return false, "not enough coins"
    end
    return true, nil
end

return Gates
