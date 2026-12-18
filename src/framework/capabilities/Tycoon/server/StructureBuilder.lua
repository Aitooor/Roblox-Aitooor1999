--!strict
-- Builds 3D dropper/structure models for purchased tycoon pads.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Blueprint = require(ReplicatedStorage.Framework.Capability.Tycoon.Blueprint)

local StructureBuilder = {}

function StructureBuilder.build(pad: Blueprint.Pad, parent: Instance): Model
    local model = Instance.new("Model")
    model.Name = `Structure_{pad.Id}`

    local px, py, pz = pad.Position[1], pad.Position[2], pad.Position[3]
    local accent = Color3.fromRGB(pad.Color[1], pad.Color[2], pad.Color[3])

    local base = Instance.new("Part")
    base.Name = "Base"
    base.Size = Vector3.new(7, 1, 7)
    base.Position = Vector3.new(px, py + 0.5, pz - 6)
    base.Color = Color3.fromRGB(45, 50, 65)
    base.Material = Enum.Material.SmoothPlastic
    base.Anchored = true
    base.Parent = model

    local pillar = Instance.new("Part")
    pillar.Name = "Pillar"
    pillar.Size = Vector3.new(2, 5, 2)
    pillar.Position = Vector3.new(px, py + 3.5, pz - 7.5)
    pillar.Color = Color3.fromRGB(70, 78, 98)
    pillar.Material = Enum.Material.Metal
    pillar.Anchored = true
    pillar.Parent = model

    local dropper = Instance.new("Part")
    dropper.Name = "Dropper"
    dropper.Size = Vector3.new(3.5, 2.2, 4.5)
    dropper.Position = Vector3.new(px, py + 5.5, pz - 5.5)
    dropper.Color = accent
    dropper.Material = Enum.Material.SmoothPlastic
    dropper.Anchored = true
    dropper.Parent = model

    local core = Instance.new("Part")
    core.Name = "Core"
    core.Size = Vector3.new(1.4, 1.4, 1.4)
    core.Position = Vector3.new(px, py + 4.1, pz - 4.2)
    core.Color = accent
    core.Material = Enum.Material.Neon
    core.Anchored = true
    core.Parent = model

    local light = Instance.new("PointLight")
    light.Color = accent
    light.Range = 14
    light.Brightness = 1.6
    light.Parent = core

    model.PrimaryPart = base
    model.Parent = parent
    return model
end

return StructureBuilder
