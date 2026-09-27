--!strict
-- Generates the playable world in code: a central island, a spawn and a ring
-- of smaller floating islands with trees. Reproducible from the repo.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Util = require(ReplicatedStorage.Shared.Util)

local WorldService = {}

local function makeIsland(position: Vector3, radius: number): Part
    local island = Instance.new("Part")
    island.Name = "Island"
    island.Shape = Enum.PartType.Cylinder
    island.Size = Vector3.new(4, radius * 2, radius * 2)
    island.CFrame = CFrame.new(position) * CFrame.Angles(0, 0, math.rad(90))
    island.Anchored = true
    island.Material = Enum.Material.Grass
    island.Color = Color3.fromRGB(96, 168, 86)
    island.TopSurface = Enum.SurfaceType.Smooth
    island.BottomSurface = Enum.SurfaceType.Smooth
    island.Parent = workspace
    return island
end

local function makeTree(position: Vector3)
    local trunk = Instance.new("Part")
    trunk.Name = "Trunk"
    trunk.Shape = Enum.PartType.Cylinder
    trunk.Size = Vector3.new(9, 2, 2)
    trunk.CFrame = CFrame.new(position + Vector3.new(0, 4.5, 0)) * CFrame.Angles(0, 0, math.rad(90))
    trunk.Anchored = true
    trunk.Material = Enum.Material.Wood
    trunk.Color = Color3.fromRGB(102, 71, 48)
    trunk.Parent = workspace

    local leaves = Instance.new("Part")
    leaves.Name = "Leaves"
    leaves.Shape = Enum.PartType.Ball
    leaves.Size = Vector3.new(11, 11, 11)
    leaves.CFrame = CFrame.new(position + Vector3.new(0, 11, 0))
    leaves.Anchored = true
    leaves.Material = Enum.Material.LeafyGrass
    leaves.Color = Color3.fromRGB(66, 140, 74)
    leaves.CanCollide = false
    leaves.Parent = workspace
end

local function makeSpawn(position: Vector3)
    local spawn = Instance.new("SpawnLocation")
    spawn.Name = "Spawn"
    spawn.Size = Vector3.new(12, 1, 12)
    spawn.CFrame = CFrame.new(position)
    spawn.Anchored = true
    spawn.Material = Enum.Material.Neon
    spawn.Color = Color3.fromRGB(120, 200, 255)
    spawn.Transparency = 0.2
    spawn.Neutral = true
    spawn.Parent = workspace
end

function WorldService.Init()
    makeIsland(Vector3.new(0, 0, 0), 70)
    makeSpawn(Vector3.new(0, 3, 0))

    for _ = 1, 8 do
        local point = Util.randomPointInDisc(Config.MapRadius)
        local distance = point.Magnitude
        local direction = if distance > 0.001 then point.Unit else Vector3.new(1, 0, 0)
        if distance < 95 then
            point = direction * 95
        end

        local radius = math.random(14, 24)
        local island = makeIsland(Vector3.new(point.X, math.random(-6, 2), point.Z), radius)

        if math.random() < 0.7 then
            local spread = radius - 8
            local offset = Vector3.new(math.random(-spread, spread), 2, math.random(-spread, spread))
            makeTree(island.Position + offset)
        end
    end
end

return WorldService
