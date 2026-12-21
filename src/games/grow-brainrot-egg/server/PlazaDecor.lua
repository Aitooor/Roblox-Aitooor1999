--!strict
-- Builds stylized market stalls, warm plaza lamps, and flower clusters grounded on Terrain.
local Workspace = game:GetService("Workspace")
local PlazaDecor = {}
local v, rgb = Vector3.new, Color3.fromRGB

local function groundY(x: number, z: number, fallback: number): number
    local rp = RaycastParams.new()
    rp.FilterType, rp.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { Workspace.Terrain }
    local hit = Workspace:Raycast(v(x, 60, z), v(0, -120, 0), rp)
    return if hit then hit.Position.Y else fallback
end

local function part(parent: Instance, name: string, sz: Vector3, cf: CFrame, c: Color3, mat: Enum.Material): Part
    local p = Instance.new("Part")
    p.Name, p.Size, p.CFrame, p.Anchored, p.CanCollide = name, sz, cf, true, false
    p.Color, p.Material, p.TopSurface, p.BottomSurface = c, mat, Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
    p.Parent = parent
    return p
end

local function buildStall(root: Instance, id: string, title: string, x: number, z: number, yaw: number, accent: Color3)
    local y, m = groundY(x, z, 5.85), Instance.new("Model")
    m.Name = `PlazaStall_{id}`
    local base = CFrame.new(x, y, z) * CFrame.Angles(0, math.rad(yaw), 0)
    local wood, cream = rgb(138, 90, 56), rgb(255, 248, 232)
    local deck = part(m, "Deck", v(11.6, 0.45, 8.6), base * CFrame.new(0, 0.22, 0), wood, Enum.Material.WoodPlanks)
    deck.CanCollide = true
    part(m, "Glow", v(12.1, 0.18, 9.1), base * CFrame.new(0, 0.08, 0), accent, Enum.Material.Neon)
    for _, sx in { -5.1, 5.1 } do
        for _, sz in { -3.6, 3.6 } do
            part(m, "Post", v(0.65, 8.6, 0.65), base * CFrame.new(sx, 4.3, sz), wood, Enum.Material.Wood)
        end
    end
    local sw = 12.6 / 5
    for i = 1, 5 do
        local cx, c = -6.3 + sw * (i - 0.5), if i % 2 == 1 then accent else cream
        local rcf = base * CFrame.new(cx, 9.1, 0) * CFrame.Angles(math.rad(-10), 0, 0)
        part(m, `Stripe_{i}`, v(sw, 0.55, 10.2), rcf, c, Enum.Material.SmoothPlastic)
    end
    local sign = part(m, "Header", v(12.4, 0.45, 0.45), base * CFrame.new(0, 9.5, 5.0), accent, Enum.Material.Neon)
    local bb = Instance.new("BillboardGui")
    bb.Size, bb.StudsOffset, bb.MaxDistance, bb.Parent = UDim2.fromOffset(210, 44), v(0, 2.1, 0), 80, sign
    local lbl = Instance.new("TextLabel")
    lbl.Size, lbl.BackgroundColor3, lbl.BackgroundTransparency = UDim2.fromScale(1, 1), rgb(22, 18, 52), 0.08
    lbl.Font, lbl.TextSize, lbl.TextColor3, lbl.Text, lbl.Parent =
        Enum.Font.GothamBlack, 18, rgb(255, 255, 255), title, bb
    local uc, us = Instance.new("UICorner"), Instance.new("UIStroke")
    uc.CornerRadius, uc.Parent, us.Color, us.Thickness, us.Parent = UDim.new(0.45, 0), lbl, accent, 2.6, lbl
    m.Parent = root
end

local function buildLamp(root: Instance, x: number, z: number)
    local y = groundY(x, z, 5.85)
    part(root, "LampPole", v(0.55, 7.6, 0.55), CFrame.new(x, y + 3.8, z), rgb(64, 58, 92), Enum.Material.Metal)
    local b =
        part(root, "LampBulb", v(1.5, 1.5, 1.5), CFrame.new(x, y + 8.0, z), rgb(255, 232, 150), Enum.Material.Neon)
    b.Shape = Enum.PartType.Ball
    local l = Instance.new("PointLight")
    l.Color, l.Brightness, l.Range, l.Parent = rgb(255, 224, 152), 1.4, 18, b
end

local function buildFlowers(root: Instance, x: number, z: number, color: Color3)
    local y = groundY(x, z, 5.85)
    local r = part(
        root,
        "FlowerBed",
        v(0.55, 3.6, 3.6),
        CFrame.new(x, y + 0.12, z) * CFrame.Angles(0, 0, math.pi / 2),
        rgb(82, 168, 88),
        Enum.Material.Grass
    )
    r.Shape = Enum.PartType.Cylinder
    for i = 1, 3 do
        local a = math.rad(i * 120)
        local p = CFrame.new(x + math.cos(a) * 1.1, y + 0.7, z + math.sin(a) * 1.1)
        part(root, "Bloom", v(0.8, 0.8, 0.8), p, color, Enum.Material.Neon).Shape = Enum.PartType.Ball
    end
end

function PlazaDecor.build(root: Folder)
    local folder = root:FindFirstChild("PlazaDecor") or Instance.new("Folder")
    folder.Name, folder.Parent = "PlazaDecor", root
    folder:ClearAllChildren()
    buildStall(folder, "FreeChest", "COFRE GRATIS", -24, 18, 145, rgb(73, 211, 255))
    buildStall(folder, "VipChest", "COFRE VIP", 24, 18, -145, rgb(255, 216, 77))
    buildStall(folder, "Tools", "MEJORAR PICOS", -28, 0, 90, rgb(66, 182, 255))
    buildStall(folder, "Skins", "TIENDA DE SKINS", 30, 10, -110, rgb(255, 96, 198))
    for i = 1, 6 do
        local a = math.rad(i * 60 + 15)
        buildLamp(folder, math.cos(a) * 13.5, math.sin(a) * 13.5)
    end
    for i, c in ipairs({ rgb(255, 112, 184), rgb(255, 224, 82), rgb(96, 224, 255), rgb(188, 136, 255) }) do
        local a = math.rad(i * 90 + 45)
        buildFlowers(folder, math.cos(a) * 20, math.sin(a) * 20, c)
    end
end

return PlazaDecor
