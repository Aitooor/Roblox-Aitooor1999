--!strict
-- Anchored part factories shared by every Worldgen builder.

local Parts = {}

local function newPart(
    parent: Instance,
    name: string,
    size: Vector3,
    position: Vector3,
    color: Color3,
    material: Enum.Material?
): Part
    local part = Instance.new("Part")
    part.Name = name
    part.Anchored = true
    part.Size = size
    part.Position = position
    part.Color = color
    part.Material = material or Enum.Material.Grass
    part.TopSurface = Enum.SurfaceType.Smooth
    part.BottomSurface = Enum.SurfaceType.Smooth
    part.Parent = parent
    return part
end

local function newDecorPart(
    parent: Instance,
    name: string,
    size: Vector3,
    cframe: CFrame,
    color: Color3,
    material: Enum.Material,
    canCollide: boolean
): Part
    local part = Instance.new("Part")
    part.Name = name
    part.Anchored = true
    part.CanCollide = canCollide
    part.Size = size
    part.CFrame = cframe
    part.Color = color
    part.Material = material
    part.TopSurface = Enum.SurfaceType.Smooth
    part.BottomSurface = Enum.SurfaceType.Smooth
    part.Parent = parent
    return part
end

local function addPerimeterRing(
    folder: Folder,
    prefix: string,
    radius: number,
    topY: number,
    width: number,
    color: Color3,
    material: Enum.Material
)
    local span = radius * 2
    local y = topY + 0.04
    newDecorPart(folder, `{prefix}N`, Vector3.new(span, 0.08, width), CFrame.new(0, y, -radius), color, material, false)
    newDecorPart(folder, `{prefix}S`, Vector3.new(span, 0.08, width), CFrame.new(0, y, radius), color, material, false)
    newDecorPart(folder, `{prefix}W`, Vector3.new(width, 0.08, span), CFrame.new(-radius, y, 0), color, material, false)
    newDecorPart(folder, `{prefix}E`, Vector3.new(width, 0.08, span), CFrame.new(radius, y, 0), color, material, false)
end

Parts.newPart = newPart
Parts.newDecorPart = newDecorPart
Parts.addPerimeterRing = addPerimeterRing

return Parts
