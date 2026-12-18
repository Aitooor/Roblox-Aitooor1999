--!strict
-- Pure targeting and spread math for AutoAttack: no Roblox APIs, unit-tested.

local Settings = require("./Settings")

local Targeting = {}

export type Point = {
    X: number,
    Y: number,
    Z: number,
}

export type Target = {
    id: number,
    X: number,
    Y: number,
    Z: number,
}

export type Settings = Settings.Settings

Targeting.resolve = Settings.resolve

function Targeting.pickNearest(origin: Point, targets: { Target }, maxRange: number): Target?
    if type(maxRange) ~= "number" or maxRange <= 0 then
        error("maxRange must be positive", 2)
    end
    local best: Target? = nil
    local bestDistSq = maxRange * maxRange
    for _, target in ipairs(targets) do
        local dx = target.X - origin.X
        local dy = target.Y - origin.Y
        local dz = target.Z - origin.Z
        local distSq = dx * dx + dy * dy + dz * dz
        if distSq <= bestDistSq then
            bestDistSq = distSq
            best = target
        end
    end
    return best
end

function Targeting.spreadAngles(count: number, spreadRadians: number): { number }
    if count <= 1 then
        return { 0 }
    end
    local angles: { number } = {}
    local step = spreadRadians / (count - 1)
    local start = -spreadRadians / 2
    for index = 1, count do
        table.insert(angles, start + (index - 1) * step)
    end
    return angles
end

return Targeting
