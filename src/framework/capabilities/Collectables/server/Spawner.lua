--!strict
-- Layouts: where the orbs go, in a fixed disc or on a world chunk.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Plan = require(ReplicatedStorage.Framework.Capability.Collectables.Plan)
local Util = require(ReplicatedStorage.Framework.Core.Util)
local Types = require(script.Parent.Types)

local HELPERS: Plan.Helpers = { hash = Util.hash, rng = Util.rng }

local Spawner = {}

function Spawner.disc(settings: any, seed: number, make: (any) -> Types.Record)
    for index, item in ipairs(Plan.generate(settings, seed, HELPERS)) do
        make({
            X = item.X,
            Y = item.Y,
            Z = item.Z,
            Value = item.Value,
            Rare = item.Rare,
            Phase = index * 1.7,
            Name = if item.Rare then `RareOrb{index}` else `Orb{index}`,
        })
    end
end

function Spawner.chunkSpawner(
    settings: any,
    seed: number,
    getWorldgen: () -> any,
    byChunk: { [string]: { Types.Record } },
    make: (any) -> Types.Record
): (number, number, { any }) -> ()
    return function(cx: number, cz: number, platforms: { any })
        local key = getWorldgen().key(cx, cz)
        if byChunk[key] then
            return
        end
        local records: { Types.Record } = {}
        for index, platform in ipairs(platforms) do
            local placements = Plan.forPlatform(settings, seed, index, platform, HELPERS)
            for position, placement in ipairs(placements) do
                records[#records + 1] = make({
                    X = platform.X + placement.OffsetX,
                    Y = platform.Y + placement.OffsetY,
                    Z = platform.Z + placement.OffsetZ,
                    Value = placement.Value,
                    Rare = placement.Rare,
                    Phase = (index + position) * 1.7,
                    Name = `Orb{cx}_{cz}_{index}_{position}`,
                })
            end
        end
        byChunk[key] = records
    end
end

function Spawner.clear(items: { Types.Record }, byChunk: { [string]: { Types.Record } })
    for _, record in ipairs(items) do
        record.part:Destroy()
    end
    table.clear(items)
    table.clear(byChunk)
end

return Spawner
