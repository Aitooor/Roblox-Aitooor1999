--!strict
-- Pure Checkpoints course math: deterministic gate list, lap advancement, and progress ratio.

local Course = {}

export type GateSpec = {
    Index: number,
    Label: string,
    Position: { number },
}

local DEFAULT_GATES: { GateSpec } = {
    { Index = 1, Label = "Gate 1", Position = { 0, 4, -24 } },
    { Index = 2, Label = "Gate 2", Position = { 24, 4, -48 } },
    { Index = 3, Label = "Gate 3", Position = { 0, 4, -72 } },
    { Index = 4, Label = "Finish", Position = { -24, 4, -48 } },
}

local function cloneGate(gate: GateSpec): GateSpec
    return {
        Index = gate.Index,
        Label = gate.Label,
        Position = { gate.Position[1], gate.Position[2], gate.Position[3] },
    }
end

function Course.defaultGates(): { GateSpec }
    local out: { GateSpec } = {}
    for _, gate in ipairs(DEFAULT_GATES) do
        table.insert(out, cloneGate(gate))
    end
    return out
end

function Course.normalise(config: any): { GateSpec }
    local raw = if type(config) == "table" then config.Checkpoints else nil
    local list = if type(raw) == "table" then raw.Gates else nil
    if type(list) == "table" then
        local valid: { GateSpec } = {}
        for index, entry: any in ipairs(list) do
            if type(entry) == "table" and type(entry.Position) == "table" and #entry.Position == 3 then
                local label = if type(entry.Label) == "string" and entry.Label ~= ""
                    then entry.Label
                    else `Gate {index}`
                table.insert(valid, {
                    Index = index,
                    Label = label,
                    Position = {
                        tonumber(entry.Position[1]) or 0,
                        tonumber(entry.Position[2]) or 4,
                        tonumber(entry.Position[3]) or 0,
                    },
                })
            end
        end
        if #valid > 0 then
            return valid
        end
    end
    return Course.defaultGates()
end

function Course.advance(current: number, total: number, laps: number): (number, number, boolean)
    if total <= 0 then
        return 0, laps, false
    end
    local safeCurrent = math.max(0, math.floor(current))
    local safeLaps = math.max(0, math.floor(laps))
    local nextGate = safeCurrent + 1
    if nextGate >= total then
        return 0, safeLaps + 1, true
    end
    return nextGate, safeLaps, false
end

function Course.progressRatio(current: number, total: number): number
    if total <= 0 then
        return 0
    end
    return math.clamp(current / total, 0, 1)
end

return Course
