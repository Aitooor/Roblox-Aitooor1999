--!strict
-- Ground aim ring part.

local Workspace = game:GetService("Workspace")

local AimRing = {}

function AimRing.make(radius: number): Part
    local ring = Instance.new("Part")
    ring.Name = "ActionAimRing"
    ring.Shape = Enum.PartType.Cylinder
    ring.Anchored = true
    ring.CanCollide = false
    ring.CastShadow = false
    ring.Material = Enum.Material.Neon
    ring.Color = Color3.fromRGB(255, 196, 72)
    ring.Transparency = 0.65
    ring.Size = Vector3.new(0.12, radius * 2, radius * 2)
    ring.Parent = Workspace
    return ring
end

return AimRing
