--!strict
-- Builds the platforms of a chunk (or bounded island) as anchored Instances.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Layout = require(ReplicatedStorage.Framework.Capability.Worldgen.Layout)
local Util = require(ReplicatedStorage.Framework.Core.Util)
local newPart = require(script.Parent.Parts).newPart

local Platform = {}

local GRASS = Color3.fromRGB(96, 156, 84)
local BARK = Color3.fromRGB(110, 76, 48)
local LEAVES = Color3.fromRGB(70, 150, 80)

local function buildPlatform(parent: Instance, platform: Layout.Platform, name: string, seed: number)
    newPart(
        parent,
        name,
        Vector3.new(platform.Radius * 2, platform.Height, platform.Radius * 2),
        Vector3.new(platform.X, platform.Y, platform.Z),
        GRASS
    )

    local random = Util.rng(Util.hash(seed, math.floor(platform.X), math.floor(platform.Z)))
    for tree = 1, platform.Trees do
        local angle = random() * math.pi * 2
        local distance = random() * platform.Radius * 0.7
        local x = platform.X + math.cos(angle) * distance
        local z = platform.Z + math.sin(angle) * distance
        newPart(
            parent,
            `${name}Trunk{tree}`,
            Vector3.new(2, 10, 2),
            Vector3.new(x, platform.Y + platform.Height / 2 + 5, z),
            BARK
        )
        newPart(
            parent,
            `${name}Leaves{tree}`,
            Vector3.new(8, 8, 8),
            Vector3.new(x, platform.Y + platform.Height / 2 + 12, z),
            LEAVES
        )
    end
end

local function buildChunk(plan: Layout.ChunkPlan): Folder
    local folder = Instance.new("Folder")
    folder.Name = plan.Key
    folder:SetAttribute("ChunkX", plan.X)
    folder:SetAttribute("ChunkZ", plan.Z)
    folder.Parent = Workspace

    for index, platform in ipairs(plan.Platforms) do
        buildPlatform(folder, platform, `Platform{index}`, plan.Seed)
    end

    if plan.Spawn then
        local spawn = Instance.new("SpawnLocation")
        spawn.Name = "Spawn"
        spawn.Anchored = true
        spawn.Size = Vector3.new(8, 1, 8)
        spawn.Position = Vector3.new(plan.Spawn.X, plan.Spawn.Y, plan.Spawn.Z)
        spawn.Parent = folder
    end

    return folder
end

Platform.GRASS = GRASS
Platform.buildPlatform = buildPlatform
Platform.buildChunk = buildChunk

return Platform
