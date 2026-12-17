--!strict
-- Pure resource meter state math: no Roblox APIs, deterministic, unit-tested.

local Spec = require("./Spec")

local Vitals = {}

export type MeterSpec = Spec.MeterSpec
export type State = { [string]: number }

Vitals.defaults = Spec.defaults
Vitals.resolve = Spec.resolve

local function findMeter(meters: { MeterSpec }, id: string): MeterSpec?
    for _, meter in ipairs(meters) do
        if meter.Id == id then
            return meter
        end
    end
    return nil
end

function Vitals.newState(meters: { MeterSpec }): State
    local state: State = {}
    for _, meter in ipairs(meters) do
        state[meter.Id] = math.clamp(meter.Start, 0, math.max(0, meter.Max))
    end
    return state
end

function Vitals.step(state: State, meters: { MeterSpec }, dt: number): State
    local nextState: State = {}
    local stepDt = math.max(0, dt)
    for _, meter in ipairs(meters) do
        local current = if type(state[meter.Id]) == "number" then state[meter.Id] else meter.Start
        local delta = (meter.RegenPerSecond - meter.DrainPerSecond) * stepDt
        nextState[meter.Id] = math.clamp(current + delta, 0, math.max(0, meter.Max))
    end
    return nextState
end

function Vitals.refill(state: State, meters: { MeterSpec }, id: string, amount: number): State
    local nextState: State = table.clone(state)
    local meter = findMeter(meters, id)
    if not meter then
        return nextState
    end
    local current = if type(nextState[id]) == "number" then nextState[id] else meter.Start
    nextState[id] = math.clamp(current + amount, 0, math.max(0, meter.Max))
    return nextState
end

function Vitals.ratio(state: State, meters: { MeterSpec }, id: string): number
    local meter = findMeter(meters, id)
    if not meter or meter.Max <= 0 then
        return 0
    end
    local current = if type(state[id]) == "number" then state[id] else 0
    return math.clamp(current / meter.Max, 0, 1)
end

return Vitals
