--!strict
-- Shared helper to query Workspace.MapAnchors and ground surfaces cleanly.

local Workspace = game:GetService("Workspace")

local AnchorUtil = {}

function AnchorUtil.pos(name: string, fallback: Vector3): Vector3
    local anchors = Workspace:FindFirstChild("MapAnchors")
    local mk = if anchors then anchors:FindFirstChild(name) else nil
    if mk and mk:IsA("BasePart") then
        return mk.Position
    end
    return fallback
end

function AnchorUtil.surfaceY(x: number, z: number, fallback: number): number
    local phys = Workspace:FindFirstChild("PhysicalMap")
    local rp = RaycastParams.new()
    rp.FilterType = Enum.RaycastFilterType.Include
    rp.FilterDescendantsInstances = if phys then { phys, Workspace.Terrain } else { Workspace.Terrain }
    local hit = Workspace:Raycast(Vector3.new(x, 80, z), Vector3.new(0, -160, 0), rp)
    return if hit then hit.Position.Y else fallback
end

return AnchorUtil
