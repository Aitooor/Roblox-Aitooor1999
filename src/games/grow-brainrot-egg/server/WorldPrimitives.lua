--!strict
-- Reusable 3D part/sign/prompt primitives and sunny island plaza builder.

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

function WorldPrimitives.sign(parent: BasePart, text: string, color: Color3, offsetY: number?)
    local gui = Instance.new("BillboardGui")
    gui.Size, gui.StudsOffset, gui.MaxDistance = UDim2.fromScale(6.2, 1.35), v(0, offsetY or 3.8, 0), 38
    gui.Parent = parent
    local lbl = Instance.new("TextLabel")
    lbl.Size, lbl.BackgroundTransparency = UDim2.fromScale(1, 1), 1
    lbl.TextColor3, lbl.Font, lbl.TextScaled, lbl.Text = color, Enum.Font.GothamBlack, true, text
    lbl.TextStrokeColor3, lbl.TextStrokeTransparency = rgb(18, 22, 36), 0.12
    lbl.Parent = gui
    return gui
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
    WorldPrimitives.part(root, name .. "Stall", v(9, 1.2, 6), pos, rgb(154, 110, 68), Enum.Material.WoodPlanks)
    local roof = WorldPrimitives.part(root, name .. "Roof", v(10, 1.0, 7), pos + v(0, 6.2, 0), color)
    WorldPrimitives.sign(roof, name, Color3.new(1, 1, 1), 2.4)
end

function WorldPrimitives.buildPlaza(root: Folder)
    require(script.Parent.TerrainIsland).build(root)
    local spawn = Instance.new("SpawnLocation")
    spawn.Name, spawn.Size, spawn.Position = "PlazaSpawn", v(8, 1, 8), v(0, 2.2, 24)
    spawn.Anchored, spawn.Transparency, spawn.CanCollide = true, 1, false
    spawn.Parent = root
    require(script.Parent.PlazaNpcs).build(root)
    local scenery = require(script.Parent.WorldScenery)
    scenery.buildPlazaScenery(root)
    scenery.buildSkyIslands(root)
    require(script.Parent.RebirthZoneBuilder).build(root)
end

return WorldPrimitives
