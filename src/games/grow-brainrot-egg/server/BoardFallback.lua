--!strict
local Workspace = game:GetService("Workspace")
local WP = require(script.Parent.WorldPrimitives)
local rgb = Color3.fromRGB

local function anchorPos(fallback: Vector3): Vector3
    local map = Workspace:FindFirstChild("PhysicalMap")
    local plaza = map and map:FindFirstChild("CentralPlaza")
    local deck = plaza and plaza:FindFirstChild("Deck")
    local rp = RaycastParams.new()
    rp.FilterType, rp.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { deck or Workspace.Terrain }
    local hit = Workspace:Raycast(Vector3.new(fallback.X, 60, fallback.Z), Vector3.new(0, -120, 0), rp)
    return if hit then hit.Position else fallback
end

return function(world: Folder, spec: any): BasePart
    local base = anchorPos(spec.fallback)
    local cf = CFrame.lookAt(Vector3.new(base.X, base.Y + 6.4, base.Z), Vector3.new(0, base.Y + 6.4, 0))
    local plinth = WP.part(
        world,
        spec.name .. "_Base",
        Vector3.new(12.8, 2.2, 2.6),
        base,
        rgb(210, 214, 228),
        Enum.Material.Marble
    )
    plinth.CFrame = cf * CFrame.new(0, -6.4, 0)
    local frame = WP.part(world, spec.name .. "_Frame", Vector3.new(12.4, 9.2, 1.1), base, rgb(26, 22, 58))
    frame.CFrame = cf
    local trim = WP.part(world, spec.name .. "_Trim", Vector3.new(12.8, 0.35, 1.3), base, spec.tint, Enum.Material.Neon)
    trim.CFrame = cf * CFrame.new(0, 4.7, 0)
    local screen = WP.part(world, spec.name .. "_Screen", Vector3.new(11.4, 8.2, 0.2), base, rgb(16, 18, 42))
    screen.CFrame = cf * CFrame.new(0, 0, -0.58)
    return screen
end
