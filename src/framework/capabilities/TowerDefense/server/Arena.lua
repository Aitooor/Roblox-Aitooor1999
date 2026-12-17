--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Path = require(ReplicatedStorage.Framework.Capability.TowerDefense.Path)
local Vec = require(script.Parent.Vec)

local Arena = {}

local function createPathSegments(parent: Instance)
    local waypoints = Path.Waypoints
    for i = 1, #waypoints - 1 do
        local a = Vec.toVector3(waypoints[i])
        local b = Vec.toVector3(waypoints[i + 1])
        local length = (b - a).Magnitude
        if length > 0 then
            local seg = Instance.new("Part")
            seg.Name = `PathSegment_{i}`
            seg.Anchored = true
            seg.CanCollide = false
            seg.Material = Enum.Material.Neon
            seg.Color = Color3.fromRGB(56, 200, 255)
            seg.Size = Vector3.new(4, 0.4, length + 4)
            seg.CFrame = CFrame.lookAt((a + b) * 0.5, b)
            seg.Parent = parent
        end
    end
end

local function createTowerPads(parent: Instance): { Part }
    local pads: { Part } = {}
    for index, pt in ipairs(Path.TowerPads) do
        local pad = Instance.new("Part")
        pad.Name = `TowerPad_{index}`
        pad.Anchored = true
        pad.CanCollide = true
        pad.Material = Enum.Material.Neon
        pad.Color = Color3.fromRGB(90, 255, 140)
        pad.Size = Vector3.new(5, 0.8, 5)
        pad.Position = Vec.toVector3(pt)
        pad.Parent = parent
        pads[index] = pad
    end
    return pads
end

function Arena.build(): (Folder, { Part })
    local existing = Workspace:FindFirstChild("TowerDefenseArena")
    if existing then
        existing:Destroy()
    end
    local arena = Instance.new("Folder")
    arena.Name = "TowerDefenseArena"
    arena.Parent = Workspace
    createPathSegments(arena)
    return arena, createTowerPads(arena)
end

return Arena
