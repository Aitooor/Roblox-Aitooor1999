--!strict
-- Resolve a clear landing near a server-owned destination.
local world = workspace
local Travel = {}
local offsets = { Vector3.zero, Vector3.new(4, 0, 0), Vector3.new(-4, 0, 0), Vector3.new(0, 0, 4) }

function Travel.move(player: Player, destination: Vector3): boolean
    local character = player.Character
    local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
    if not character or not root or not root:IsA("BasePart") then
        return false
    end
    local ray = RaycastParams.new()
    ray.FilterType, ray.FilterDescendantsInstances = Enum.RaycastFilterType.Exclude, { character }
    ray.RespectCanCollide = true
    local overlap = OverlapParams.new()
    overlap.FilterType, overlap.FilterDescendantsInstances = Enum.RaycastFilterType.Exclude, { character }
    overlap.RespectCanCollide = true
    for _, offset in offsets do
        local point = destination + offset
        local hit = world:Raycast(point + Vector3.new(0, 7, 0), Vector3.new(0, -20, 0), ray)
        if hit and hit.Normal.Y > 0.65 then
            local landing = hit.Position + Vector3.new(0, 3.5, 0)
            if #world:GetPartBoundsInBox(CFrame.new(landing), Vector3.new(3, 5, 3), overlap) == 0 then
                character:PivotTo(CFrame.new(landing) * root.CFrame.Rotation)
                root.AssemblyLinearVelocity, root.AssemblyAngularVelocity = Vector3.zero, Vector3.zero
                return true
            end
        end
    end
    return false
end

return Travel
