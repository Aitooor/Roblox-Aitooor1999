--!strict
local Parts = {}

function Parts.add(model: Model, size: Vector3, pos: Vector3, color: Color3, shape: Enum.PartType?): Part
    local part = Instance.new("Part")
    part.Size, part.Position, part.Color = size, pos, color
    part.Shape, part.Anchored, part.CanCollide = shape or Enum.PartType.Block, true, false
    part.Material, part.Parent = Enum.Material.SmoothPlastic, model
    return part
end

function Parts.ball(model: Model, size: Vector3, pos: Vector3, color: Color3): Part
    return Parts.add(model, size, pos, color, Enum.PartType.Ball)
end

return Parts
