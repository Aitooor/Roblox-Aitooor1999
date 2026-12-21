--!strict
-- Sunny stylized island using real Workspace.Terrain (3D grass, sand, ocean, raised crater & bridges).
local Workspace = game:GetService("Workspace")
local TerrainIsland = {}
local v, rgb = Vector3.new, Color3.fromRGB

local function makePart(parent: Instance, name: string, sz: Vector3, cf: CFrame, c: Color3, mat: Enum.Material)
    local p = Instance.new("Part")
    p.Name, p.Size, p.CFrame, p.Anchored, p.Color, p.Material, p.Parent = name, sz, cf, true, c, mat, parent
    return p
end

local function groundY(x: number, z: number, fallback: number): number
    local rp = RaycastParams.new()
    rp.FilterType, rp.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { Workspace.Terrain }
    local hit = Workspace:Raycast(v(x, 60, z), v(0, -120, 0), rp)
    return if hit then hit.Position.Y else fallback
end

local function disc(parent: Instance, name: string, h: number, d: number, y: number, c: Color3, mat: Enum.Material)
    local p = makePart(parent, name, v(h, d, d), CFrame.new(0, y, 0) * CFrame.Angles(0, 0, math.pi / 2), c, mat)
    p.Shape, p.CanCollide = Enum.PartType.Cylinder, false
end

local function buildWoodBridge(parent: Folder, angDeg: number)
    local dir = v(math.cos(math.rad(angDeg)), 0, math.sin(math.rad(angDeg)))
    local baseY = groundY(dir.X * 48, dir.Z * 48, 5.8) - 0.35
    local cf = CFrame.lookAt(dir * 70 + v(0, baseY, 0), dir * 105 + v(0, baseY, 0))
    makePart(parent, "WoodBridgeDeck", v(9.2, 0.75, 42), cf, rgb(168, 122, 74), Enum.Material.WoodPlanks)
    for _, s in { -4.3, 4.3 } do
        makePart(parent, "WoodRail", v(0.5, 1.1, 42), cf * CFrame.new(s, 0.9, 0), rgb(132, 92, 52), Enum.Material.Wood)
        for z = -16, 16, 16 do
            local p = makePart(
                parent,
                "BridgePost",
                v(0.75, 3, 0.75),
                cf * CFrame.new(s, 1.6, z),
                rgb(112, 76, 44),
                Enum.Material.Wood
            )
            local l = makePart(
                parent,
                "Lantern",
                v(0.72, 0.72, 0.72),
                p.CFrame * CFrame.new(0, 1.75, 0),
                rgb(255, 232, 150),
                Enum.Material.Neon
            )
            l.Shape, l.CanCollide = Enum.PartType.Ball, false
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
    t:FillCylinder(CFrame.new(0, -1.6, 0), 4.0, 66, Enum.Material.Sand)
    t:FillCylinder(CFrame.new(0, -0.2, 0), 4.0, 58, Enum.Material.Grass)
    t:FillCylinder(CFrame.new(0, 0.9, 0), 1.8, 26, Enum.Material.Cobblestone)
    for i = 1, 6 do
        local a = math.rad(i * 60 + 30)
        t:FillBall(v(math.cos(a) * 54, 0.4, math.sin(a) * 54), 9, Enum.Material.Grass)
    end
    local cy = groundY(0, 0, 5.85)
    disc(root, "BossCrater", 0.42, 17.0, cy + 0.08, rgb(228, 218, 198), Enum.Material.Slate)
    disc(root, "CraterGlow", 0.36, 15.0, cy + 0.14, rgb(96, 222, 255), Enum.Material.Neon)
    disc(root, "CraterCore", 0.46, 13.4, cy + 0.16, rgb(64, 72, 108), Enum.Material.Cobblestone)
    for _, angDeg in { 0, 120, 240 } do
        buildWoodBridge(root, angDeg)
    end
end

return TerrainIsland
