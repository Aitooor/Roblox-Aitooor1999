--!strict
-- Normalises configured zone gate lists and applies defaults.

local GateTypes = require("./GateTypes")
local GateValidators = require("./GateValidators")

export type Gate = GateTypes.Gate

local GateNormaliser = {}

local DEFAULTS: { Gate } = {
    {
        Id = "meadow_gate",
        Name = "Crystal Meadow",
        Cost = 100,
        Position = { 0, 8, -45 },
        Size = { 24, 16, 2 },
        Color = { 90, 200, 255 },
    },
    {
        Id = "obsidian_gate",
        Name = "Obsidian Sanctum",
        Cost = 350,
        Position = { 0, 8, -90 },
        Size = { 24, 16, 2 },
        Color = { 180, 95, 255 },
    },
}

local function normaliseGate(raw: any): Gate
    if type(raw) ~= "table" then
        error("gate entry must be a table", 3)
    end
    local id = GateValidators.nonEmpty(raw.Id, "gate Id")
    local name = if raw.Name ~= nil then GateValidators.nonEmpty(raw.Name, `gate {id} Name`) else id
    local cost = GateValidators.whole(if raw.Cost == nil then 100 else raw.Cost, `gate {id} Cost`, 0)
    return {
        Id = id,
        Name = name,
        Cost = cost,
        Position = GateValidators.vec3(raw.Position, `gate {id} Position`, { 0, 8, -45 }, false),
        Size = GateValidators.vec3(raw.Size, `gate {id} Size`, { 24, 16, 2 }, true),
        Color = GateValidators.rgb(raw.Color, `gate {id} Color`, { 90, 200, 255 }),
    }
end

local function extractRawList(config: any): any
    if type(config) == "table" and type(config.Zones) == "table" then
        if type(config.Zones.Gates) == "table" then
            return config.Zones.Gates
        elseif type(config.Zones.List) == "table" then
            return config.Zones.List
        elseif #config.Zones > 0 then
            return config.Zones
        end
    end
    return nil
end

function GateNormaliser.normalise(config: any): { Gate }
    local rawList = extractRawList(config)
    local source = if rawList ~= nil then rawList else DEFAULTS
    local result: { Gate } = {}
    local seen: { [string]: boolean } = {}
    for _, entry in ipairs(source) do
        local gate = normaliseGate(entry)
        if seen[gate.Id] then
            error(`duplicate gate id: {gate.Id}`, 2)
        end
        seen[gate.Id] = true
        table.insert(result, gate)
    end
    return result
end

return GateNormaliser
