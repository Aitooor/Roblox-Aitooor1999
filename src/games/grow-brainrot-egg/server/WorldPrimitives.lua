--!strict
-- Reusable 3D part/sign/prompt primitives and plaza foundation builder.

local WorldPrimitives = {}
local v, rgb = Vector3.new, Color3.fromRGB

function WorldPrimitives.part(
    parent: Instance,
    name: string,
    size: Vector3,
    pos: Vector3,
    color: Color3,
    mat: Enum.Material?
): Part
    local p = Instance.new("Part")
    p.Name, p.Size, p.Position, p.Anchored = name, size, pos, true
    p.Color, p.Material = color, mat or Enum.Material.SmoothPlastic
    p.Parent = parent
    return p
end

local function cyl(root: Folder, name: string, h: number, d: number, y: number, c: Color3, m: Enum.Material?)
    local p = WorldPrimitives.part(root, name, v(h, d, d), v(0, y, 0), c, m)
    p.Shape, p.Orientation = Enum.PartType.Cylinder, v(0, 0, 90)
end

function WorldPrimitives.sign(parent: BasePart, text: string, color: Color3, offsetY: number?)
    local gui = Instance.new("BillboardGui")
    gui.Size, gui.StudsOffset, gui.MaxDistance = UDim2.fromScale(7.5, 1.7), v(0, offsetY or 4.5, 0), 58
    gui.Parent = parent
    local lbl = Instance.new("TextLabel")
    lbl.Size, lbl.BackgroundColor3, lbl.BackgroundTransparency = UDim2.fromScale(1, 1), rgb(16, 14, 44), 0.12
    lbl.TextColor3, lbl.Font, lbl.TextScaled, lbl.Text = color, Enum.Font.GothamBlack, true, text
    lbl.Parent = gui
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = lbl
    local stroke = Instance.new("UIStroke")
    stroke.Color, stroke.Thickness = color, 2
    stroke.Parent = lbl
end

function WorldPrimitives.prompt(parent: Instance, action: string, obj: string, tab: string): ProximityPrompt
    local pp = Instance.new("ProximityPrompt")
    pp.ActionText, pp.ObjectText, pp.RequiresLineOfSight = action, obj, false
    pp.MaxActivationDistance, pp.HoldDuration = 13, 0
    pp:SetAttribute("OpenTab", tab)
    pp.Parent = parent
    return pp
end

function WorldPrimitives.stall(root: Folder, name: string, pos: Vector3, color: Color3)
    WorldPrimitives.part(root, name .. "Stall", v(10, 1.2, 7), pos, rgb(36, 26, 72))
    local roof =
        WorldPrimitives.part(root, name .. "Roof", v(11, 1.4, 8), pos + v(0, 6.5, 0), color, Enum.Material.Neon)
    WorldPrimitives.sign(roof, name, color)
end

function WorldPrimitives.buildPlaza(root: Folder)
    local slate, grass, stone = Enum.Material.Slate, Enum.Material.Grass, Enum.Material.Cobblestone
    cyl(root, "IslandCliffA", 6, 86, -3.2, rgb(138, 128, 168), slate)
    cyl(root, "IslandCliffB", 7, 66, -9, rgb(118, 108, 148), slate)
    cyl(root, "IslandCliffC", 7, 42, -15.5, rgb(94, 84, 128), slate)
    cyl(root, "PlazaRim", 0.45, 93, 0.1, rgb(255, 208, 68), Enum.Material.Neon)
    cyl(root, "PlazaGrassRim", 1.1, 92, 0.25, rgb(64, 168, 102), grass)
    cyl(root, "CosmicPlaza", 0.9, 78, 0.45, rgb(126, 114, 158), stone)
    cyl(root, "BossCrater", 1.2, 22, 0.9, rgb(232, 182, 48), Enum.Material.SmoothPlastic)
    cyl(root, "CraterCore", 1.25, 19.2, 0.92, rgb(76, 56, 122))
    for i = 1, 6 do
        local ang = ((i - 1) / 6) * math.pi * 2
        local spoke = WorldPrimitives.part(
            root,
            "PlazaSpoke" .. tostring(i),
            v(1.6, 0.14, 24),
            v(0, 0.94, 0),
            rgb(232, 186, 54),
            Enum.Material.SmoothPlastic
        )
        spoke.CFrame = CFrame.new(math.cos(ang) * 25, 0.94, math.sin(ang) * 25)
            * CFrame.Angles(0, -ang + math.pi / 2, 0)
        spoke.CanCollide, spoke.CanTouch, spoke.CanQuery = false, false, false
    end
    local spawn = Instance.new("SpawnLocation")
    spawn.Name, spawn.Size, spawn.Position = "PlazaSpawn", v(10, 1, 10), v(0, 1.1, 20)
    spawn.Anchored, spawn.Transparency, spawn.Color = true, 0.55, rgb(188, 136, 255)
    spawn.Parent = root
    require(script.Parent.PlazaProps).buildPlazaStations(root)
    require(script.Parent.PlazaNpcs).build(root)
    local scenery = require(script.Parent.WorldScenery)
    scenery.buildPlazaScenery(root)
    scenery.buildSkyIslands(root)
    require(script.Parent.RebirthZoneBuilder).build(root)
end

return WorldPrimitives
