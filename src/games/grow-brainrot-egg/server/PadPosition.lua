--!strict
local Workspace = game:GetService("Workspace")
local v = Vector3.new
return function(name: string, fallback: Vector3): Vector3
    local anchors = Workspace:FindFirstChild("MapAnchors")
    local mk = if anchors then anchors:FindFirstChild(name) else nil
    if mk and mk:IsA("BasePart") then
        return mk.Position
    end
    local physical = Workspace:FindFirstChild("PhysicalMap")
    local plaza = physical and physical:FindFirstChild("CentralPlaza")
    local deck = plaza and plaza:FindFirstChild("Deck")
    if deck and deck:IsA("BasePart") then
        local height = deck.Position.Y
            + (if deck:IsA("Part") and deck.Shape == Enum.PartType.Cylinder then deck.Size.X else deck.Size.Y) / 2
            + 0.24
        return v(math.clamp(fallback.X, -26, 31), height, fallback.Z)
    end
    local rp = RaycastParams.new()
    rp.FilterType, rp.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { Workspace.Terrain }
    local hit = Workspace:Raycast(v(fallback.X, 60, fallback.Z), v(0, -120, 0), rp)
    return if hit then hit.Position + v(0, 0.15, 0) else fallback
end
