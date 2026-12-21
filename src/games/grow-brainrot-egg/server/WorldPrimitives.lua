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
    gui.Size, gui.StudsOffset, gui.MaxDistance = UDim2.fromOffset(186, 44), v(0, offsetY or 4.5, 0), 120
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
    WorldPrimitives.part(root, "Ground", v(280, 4, 280), v(0, -2, 0), rgb(20, 16, 48))
    cyl(root, "PlazaRim", 0.6, 88.5, 0.3, rgb(142, 92, 255), Enum.Material.Neon)
    cyl(root, "CosmicPlaza", 0.8, 86, 0.4, rgb(42, 26, 88))
    cyl(root, "BossCrater", 1.2, 22, 0.9, rgb(188, 136, 255), Enum.Material.Neon)
    cyl(root, "CraterCore", 1.25, 19.2, 0.92, rgb(28, 18, 62))
    local spawn = Instance.new("SpawnLocation")
    spawn.Name, spawn.Size, spawn.Position = "PlazaSpawn", v(10, 1, 10), v(0, 0.9, 26)
    spawn.Anchored, spawn.Transparency, spawn.Color = true, 0.6, rgb(188, 136, 255)
    spawn.Parent = root
    require(script.Parent.PlazaProps).buildPlazaStations(root)
end

return WorldPrimitives
