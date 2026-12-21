--!strict
-- Reusable 3D part/sign/stall builders for the Cosmic Plaza and plots.

local WorldPrimitives = {}

function WorldPrimitives.part(
    parent: Instance,
    name: string,
    size: Vector3,
    pos: Vector3,
    color: Color3,
    mat: Enum.Material?
): Part
    local p = Instance.new("Part")
    p.Name = name
    p.Size = size
    p.Position = pos
    p.Anchored = true
    p.Color = color
    p.Material = mat or Enum.Material.SmoothPlastic
    p.Parent = parent
    return p
end

function WorldPrimitives.sign(parent: BasePart, text: string, color: Color3)
    local gui = Instance.new("BillboardGui")
    gui.Size = UDim2.fromOffset(180, 44)
    gui.StudsOffset = Vector3.new(0, 4.5, 0)
    gui.Parent = parent
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.fromScale(1, 1)
    lbl.BackgroundColor3 = Color3.fromRGB(17, 19, 49)
    lbl.BackgroundTransparency = 0.15
    lbl.TextColor3 = color
    lbl.Font = Enum.Font.GothamBlack
    lbl.TextScaled = true
    lbl.Text = text
    lbl.Parent = gui
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = lbl
end

function WorldPrimitives.stall(root: Folder, name: string, pos: Vector3, color: Color3)
    WorldPrimitives.part(root, name .. "Stall", Vector3.new(10, 1.2, 7), pos, Color3.fromRGB(36, 26, 72))
    local roof = WorldPrimitives.part(
        root,
        name .. "Roof",
        Vector3.new(11, 1.4, 8),
        pos + Vector3.new(0, 6.5, 0),
        color,
        Enum.Material.Neon
    )
    WorldPrimitives.sign(roof, name, color)
end

function WorldPrimitives.buildPlaza(root: Folder)
    WorldPrimitives.part(root, "Ground", Vector3.new(260, 4, 260), Vector3.new(0, -2, 0), Color3.fromRGB(24, 20, 56))
    local plaza = WorldPrimitives.part(
        root,
        "CosmicPlaza",
        Vector3.new(86, 0.8, 86),
        Vector3.new(0, 0.4, 0),
        Color3.fromRGB(48, 30, 96)
    )
    plaza.Shape, plaza.Orientation = Enum.PartType.Cylinder, Vector3.new(0, 0, 90)
    local crater = WorldPrimitives.part(
        root,
        "BossCrater",
        Vector3.new(1.2, 22, 22),
        Vector3.new(0, 0.9, 0),
        Color3.fromRGB(188, 136, 255),
        Enum.Material.Neon
    )
    crater.Shape, crater.Orientation = Enum.PartType.Cylinder, Vector3.new(0, 0, 90)
    local spawn = Instance.new("SpawnLocation")
    spawn.Name, spawn.Size, spawn.Position = "PlazaSpawn", Vector3.new(10, 1, 10), Vector3.new(0, 0.9, 26)
    spawn.Anchored, spawn.Transparency, spawn.Color = true, 0.6, Color3.fromRGB(188, 136, 255)
    spawn.Parent = root
    WorldPrimitives.stall(root, "TOOLS", Vector3.new(-28, 0.8, -22), Color3.fromRGB(82, 232, 255))
    WorldPrimitives.stall(root, "EGGS", Vector3.new(28, 0.8, -22), Color3.fromRGB(82, 255, 168))
    WorldPrimitives.stall(root, "WHEEL", Vector3.new(-28, 0.8, 22), Color3.fromRGB(255, 206, 56))
    WorldPrimitives.stall(root, "AVATARS", Vector3.new(28, 0.8, 22), Color3.fromRGB(255, 96, 198))
end

return WorldPrimitives
