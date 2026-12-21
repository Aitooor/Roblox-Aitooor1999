--!strict
-- GroundPlacement: raycasts against Terrain + optional ground parts so props,
-- stalls, pads, chests, and NPCs always sit flush on the real surface.

local Workspace = game:GetService("Workspace")

local GroundPlacement = {}

function GroundPlacement.resolveGroundY(x: number, z: number, fallbackY: number?, extraFilter: { Instance }?): number
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Include
    local targets: { Instance } = { Workspace.Terrain }
    if extraFilter then
        for _, inst in extraFilter do
            table.insert(targets, inst)
        end
    end
    params.FilterDescendantsInstances = targets
    params.IgnoreWater = true

    local origin = Vector3.new(x, 120, z)
    local hit = Workspace:Raycast(origin, Vector3.new(0, -240, 0), params)
    if hit then
        return hit.Position.Y
    end
    return fallbackY or 0
end

function GroundPlacement.placeOnGround(model: PVInstance, x: number, z: number, yawDeg: number?, yOffset: number?)
    local groundY = GroundPlacement.resolveGroundY(x, z, 0)
    local rot = CFrame.Angles(0, math.rad(yawDeg or 0), 0)
    if model:IsA("Model") then
        local cf, size = model:GetBoundingBox()
        local pivot = model:GetPivot()
        local bottomOffset = pivot.Position.Y - (cf.Position.Y - size.Y * 0.5)
        model:PivotTo(CFrame.new(x, groundY + bottomOffset + (yOffset or 0), z) * rot)
    elseif model:IsA("BasePart") then
        model.CFrame = CFrame.new(x, groundY + model.Size.Y * 0.5 + (yOffset or 0), z) * rot
    end
end

return GroundPlacement
