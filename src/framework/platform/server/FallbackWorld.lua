--!strict
-- A world built without the capability system.
--
-- `Worldgen` is the right way to build a world, and this is not that. It exists because the
-- capability parts refused to load in a live server ("Requested module experienced an error while
-- loading", all fourteen of them) while the **pure** modules they are made of load fine. Until the
-- loader is fixed, a game can still have ground under the first player by doing here what the
-- capability does: same pure `Layout`, same geometry, same colours.
--
-- TEMPORARY. When the capability boot works again, delete this file and the call to it.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Layout = require(ReplicatedStorage.Framework.Capabilities.Worldgen.Layout)
local Chunks = require(ReplicatedStorage.Framework.Capabilities.Worldgen.Chunks)
local Util = require(ReplicatedStorage.Framework.Core.Util)

local DEFAULT_SEED = 20260927
local GRASS = Color3.fromRGB(96, 156, 84)
local HELPERS = { hash = Util.hash, rng = Util.rng, key = Chunks.key }

local FallbackWorld = {}

export type Report = {
    Ok: boolean,
    Platforms: number,
    Spawn: string,
    Why: string?,
}

local function newPlatform(parent: Instance, entry: any, name: string)
    local part = Instance.new("Part")
    part.Name = name
    part.Anchored = true
    part.Size = Vector3.new(entry.Radius * 2, entry.Height, entry.Radius * 2)
    part.Position = Vector3.new(entry.X, entry.Y, entry.Z)
    part.Color = GRASS
    part.Material = Enum.Material.Grass
    part.TopSurface = Enum.SurfaceType.Smooth
    part.BottomSurface = Enum.SurfaceType.Smooth
    part.Parent = parent
end

function FallbackWorld.build(config: any): Report
    local spec = if type(config) == "table" then config.Worldgen else nil
    if type(spec) ~= "table" then
        return { Ok = false, Platforms = 0, Spawn = "-", Why = "no Worldgen config" }
    end

    local folder = Instance.new("Folder")
    folder.Name = "World"
    folder.Parent = workspace

    local platforms = 0
    local spawnAt = Vector3.new(0, 8, 0)

    if spec.Mode == "Bounded" then
        local area = Layout.bounded(spec, DEFAULT_SEED, HELPERS)
        newPlatform(folder, {
            Radius = area.Central.Radius,
            Height = area.Central.Height,
            X = 0,
            Y = area.Spawn.Y - area.Central.Height / 2,
            Z = 0,
        }, "Central")
        platforms += 1
        for index, island in ipairs(area.Islands) do
            newPlatform(folder, island, `Island{index}`)
            platforms += 1
        end
        spawnAt = Vector3.new(area.Spawn.X, area.Spawn.Y, area.Spawn.Z)
    else
        local plan = Layout.chunk(spec, DEFAULT_SEED, 0, 0, HELPERS)
        for index, entry in ipairs(plan.Platforms) do
            newPlatform(folder, entry, `Platform{index}`)
            platforms += 1
        end
        if plan.Spawn then
            spawnAt = Vector3.new(plan.Spawn.X, plan.Spawn.Y, plan.Spawn.Z)
        end
    end

    local spawn = Instance.new("SpawnLocation")
    spawn.Name = "Spawn"
    spawn.Anchored = true
    spawn.Size = Vector3.new(8, 1, 8)
    spawn.Position = spawnAt
    spawn.Parent = folder

    return { Ok = true, Platforms = platforms, Spawn = `{spawnAt.X},{spawnAt.Y},{spawnAt.Z}` }
end

return FallbackWorld
