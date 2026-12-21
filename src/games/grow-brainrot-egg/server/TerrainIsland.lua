--!strict
-- Sunny stylized island using real Workspace.Terrain (3D grass, sand, ocean, wood bridges).

local Workspace = game:GetService("Workspace")

local TerrainIsland = {}
local v, rgb = Vector3.new, Color3.fromRGB

local function makePart(parent: Instance, name: string, sz: Vector3, cf: CFrame, c: Color3, mat: Enum.Material)
    local p = Instance.new("Part")
    p.Name, p.Size, p.CFrame, p.Anchored = name, sz, cf, true
    p.Color, p.Material, p.Parent = c, mat, parent
    return p
end

local function buildWoodBridge(parent: Folder, angDeg: number)
    local dir = v(math.cos(math.rad(angDeg)), 0, math.sin(math.rad(angDeg)))
    local cf = CFrame.lookAt(dir * 74 + v(0, 1.5, 0), dir * 105 + v(0, 1.5, 0))
    makePart(parent, "WoodBridgeDeck", v(8.6, 0.7, 36), cf, rgb(168, 122, 74), Enum.Material.WoodPlanks)
    for _, side in { -4.1, 4.1 } do
        local railCf = cf * CFrame.new(side, 0.9, 0)
        makePart(parent, "WoodRail", v(0.5, 1.1, 36), railCf, rgb(132, 92, 52), Enum.Material.Wood)
        for z = -14, 14, 14 do
            local p = makePart(
                parent,
                "BridgePost",
                v(0.7, 2.8, 0.7),
                cf * CFrame.new(side, 1.5, z),
                rgb(112, 76, 44),
                Enum.Material.Wood
            )
            local lamp = makePart(
                parent,
                "Lantern",
                v(0.65, 0.65, 0.65),
                p.CFrame * CFrame.new(0, 1.6, 0),
                rgb(255, 232, 164),
                Enum.Material.Neon
            )
            lamp.Shape, lamp.CanCollide = Enum.PartType.Ball, false
        end
    end
end

function TerrainIsland.build(root: Folder)
    local t = Workspace.Terrain
    t:Clear()
    t.WaterColor, t.WaterReflectance, t.WaterTransparency = rgb(44, 178, 224), 0.75, 0.25
    t.WaterWaveSize, t.WaterWaveSpeed = 0.14, 8
    pcall(function()
        (t :: any).Decoration = true
    end)
    t:FillBlock(CFrame.new(0, -5, 0), v(520, 8, 520), Enum.Material.Water)
    t:FillCylinder(CFrame.new(0, -1.6, 0), 4.0, 64, Enum.Material.Sand)
    t:FillCylinder(CFrame.new(0, -0.2, 0), 4.0, 56, Enum.Material.Grass)
    t:FillCylinder(CFrame.new(0, 0.9, 0), 1.8, 24, Enum.Material.Cobblestone)
    for i = 1, 6 do
        local a = math.rad(i * 60 + 30)
        t:FillBall(v(math.cos(a) * 52, 0.4, math.sin(a) * 52), 9, Enum.Material.Grass)
    end
    local rot = CFrame.Angles(0, 0, math.pi / 2)
    local cr = makePart(
        root,
        "BossCrater",
        v(0.35, 16, 16),
        CFrame.new(0, 1.85, 0) * rot,
        rgb(228, 218, 198),
        Enum.Material.Slate
    )
    cr.Shape, cr.CanCollide = Enum.PartType.Cylinder, false
    local co = makePart(
        root,
        "CraterCore",
        v(0.4, 13.2, 13.2),
        CFrame.new(0, 1.88, 0) * rot,
        rgb(104, 118, 138),
        Enum.Material.Cobblestone
    )
    co.Shape, co.CanCollide = Enum.PartType.Cylinder, false
    for _, angDeg in { 0, 120, 240 } do
        buildWoodBridge(root, angDeg)
    end
end

return TerrainIsland
