--!strict
-- Validates world specs and resolves defaults and mode invariants.

local LayoutTypes = require("./LayoutTypes")

local LayoutSettings = {}

type FieldRule = {
    key: string,
    default: number,
    min: number,
    max: number,
}

local SPEC_FIELDS: { FieldRule } = {
    { key = "ChunkSize", default = 256, min = 16, max = 4096 },
    { key = "ViewChunks", default = 2, min = 0, max = 8 },
    { key = "PlatformsMin", default = 1, min = 1, max = 16 },
    { key = "PlatformsMax", default = 3, min = 1, max = 32 },
    { key = "PlatformMinRadius", default = 12, min = 1, max = 256 },
    { key = "PlatformMaxRadius", default = 24, min = 1, max = 512 },
    { key = "PlatformMinHeight", default = 4, min = 1, max = 64 },
    { key = "PlatformMaxHeight", default = 8, min = 1, max = 128 },
    { key = "PlatformMinY", default = 30, min = 0, max = 1024 },
    { key = "PlatformMaxY", default = 70, min = 0, max = 2048 },
    { key = "TreeMin", default = 2, min = 0, max = 64 },
    { key = "TreeMax", default = 6, min = 0, max = 64 },
    { key = "MapRadius", default = 130, min = 32, max = 4096 },
    { key = "IslandCount", default = 8, min = 0, max = 64 },
    { key = "IslandDistance", default = 60, min = 1, max = 4096 },
    { key = "CentralRadius", default = 70, min = 8, max = 2048 },
    { key = "CentralHeight", default = 6, min = 1, max = 256 },
}

local MIN_MAX_PAIRS = {
    { "PlatformsMin", "PlatformsMax" },
    { "PlatformMinRadius", "PlatformMaxRadius" },
    { "PlatformMinHeight", "PlatformMaxHeight" },
    { "PlatformMinY", "PlatformMaxY" },
    { "TreeMin", "TreeMax" },
}

local function number(value: any, fallback: number, label: string, minimum: number, maximum: number): number
    if value == nil then
        return fallback
    end
    if type(value) ~= "number" or value < minimum or value > maximum then
        error(`{label} must be a number between {minimum} and {maximum}`, 3)
    end
    return value
end

function LayoutSettings.mode(spec: any): LayoutTypes.Mode
    if type(spec) == "table" and spec.Mode == "Bounded" then
        return "Bounded"
    end
    return "Infinite"
end

-- The resolved numbers a spec actually means, with the mode's invariants applied.
function LayoutSettings.resolve(spec: any): any
    if spec ~= nil and type(spec) ~= "table" then
        error("world spec must be a table", 2)
    end
    local configured = spec or {}
    local resolved: { [string]: number } = {}
    for _, rule in ipairs(SPEC_FIELDS) do
        resolved[rule.key] = number(configured[rule.key], rule.default, rule.key, rule.min, rule.max)
    end
    for _, pair in ipairs(MIN_MAX_PAIRS) do
        if resolved[pair[1]] > resolved[pair[2]] then
            error(`{pair[1]} must not be above {pair[2]}`, 2)
        end
    end
    -- A platform must fit inside the chunk it belongs to.
    if resolved.PlatformMaxRadius * 2 > resolved.ChunkSize then
        error("PlatformMaxRadius must not exceed half the ChunkSize", 2)
    end
    -- The map-radius invariant only constrains a bounded area.
    if
        LayoutSettings.mode(spec) == "Bounded"
        and resolved.IslandDistance + resolved.PlatformMaxRadius > resolved.MapRadius
    then
        error("IslandDistance + PlatformMaxRadius must stay inside MapRadius", 2)
    end
    return resolved
end

return LayoutSettings
