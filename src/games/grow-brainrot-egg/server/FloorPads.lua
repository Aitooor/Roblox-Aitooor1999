--!strict
-- Physical floor pads grounded via terrain raycast: wide spacing, distinct egg tiers, Spanish labels.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Eggs = require(ReplicatedStorage.Games.GrowBrainrotEgg.Eggs)
local FloorPadActions = require(script.Parent.FloorPadActions)
local MeshHelper = require(script.Parent.MeshHelper)
local FloorPads = {}
local v, rgb = Vector3.new, Color3.fromRGB
local debounce: { [Player]: number } = setmetatable({}, { __mode = "k" }) :: any

local EGG_COLORS = {
    rgb(76, 226, 138),
    rgb(73, 211, 255),
    rgb(255, 148, 56),
    rgb(198, 102, 255),
    rgb(255, 216, 77),
}

local function groundY(x: number, z: number, fallback: number): number
    local rp = RaycastParams.new()
    rp.FilterType, rp.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { Workspace.Terrain }
    local hit = Workspace:Raycast(v(x, 60, z), v(0, -120, 0), rp)
    return if hit then hit.Position.Y + 0.15 else fallback
end

local function makePad(root: Folder, name: string, pos: Vector3, c: Color3, title: string, sub: string, mesh: string?)
    local rim = Instance.new("Part")
    rim.Name, rim.Size, rim.Anchored = name .. "_Rim", v(6.6, 0.72, 6.6), true
    rim.Position, rim.Color, rim.Material = pos - v(0, 0.14, 0), c, Enum.Material.Neon
    rim.CanCollide, rim.CanTouch, rim.CanQuery, rim.Parent = false, false, false, root
    local pad = Instance.new("Part")
    pad.Name, pad.Size, pad.Anchored = name, v(5.8, 0.84, 5.8), true
    pad.Position, pad.Color, pad.Material = pos, c:Lerp(rgb(28, 32, 52), 0.35), Enum.Material.SmoothPlastic
    pad.Parent = root
    local sg = Instance.new("SurfaceGui")
    sg.Face, sg.AlwaysOnTop, sg.Parent = Enum.NormalId.Top, false, pad
    local lbl = Instance.new("TextLabel")
    lbl.Size, lbl.BackgroundTransparency = UDim2.fromScale(0.92, 0.85), 1
    lbl.Position, lbl.Font, lbl.TextScaled = UDim2.fromScale(0.04, 0.08), Enum.Font.GothamBlack, true
    lbl.TextColor3, lbl.TextStrokeTransparency = Color3.new(1, 1, 1), 0.15
    lbl.Text, lbl.Parent = title .. "\n" .. sub, sg
    local bb = Instance.new("BillboardGui")
    bb.Size, bb.StudsOffset, bb.MaxDistance, bb.Parent = UDim2.fromScale(6.2, 1.45), v(0, 4.5, 0), 50, pad
    local bl = lbl:Clone()
    bl.Size, bl.Position, bl.Text = UDim2.fromScale(1, 1), UDim2.new(), title .. " " .. sub
    bl.TextColor3, bl.TextStrokeColor3, bl.TextStrokeTransparency =
        c:Lerp(Color3.new(1, 1, 1), 0.35), rgb(18, 22, 36), 0.08
    bl.Parent = bb
    if mesh then
        MeshHelper.clone(mesh, pad, CFrame.new(pos + v(0, 2.3, 0)), c, 0.78)
    end
    return pad
end

local function onTouch(pad: BasePart, fn: (Player) -> ())
    pad.Touched:Connect(function(hit: BasePart)
        local plr = Players:GetPlayerFromCharacter(hit.Parent)
        if not plr or (debounce[plr] or 0) > os.clock() then
            return
        end
        debounce[plr] = os.clock() + 0.8
        fn(plr)
    end)
end

function FloorPads.start(center: Vector3, remotes: { [string]: RemoteEvent })
    local world = Workspace:FindFirstChild("BrainrotWorld") or Workspace
    local root = world:FindFirstChild("FloorPads") or Instance.new("Folder")
    root.Name, root.Parent = "FloorPads", world
    local y = 5.95
    local eggOffsets = { v(14, 0, 20), v(22, 0, 10), v(25, 0, 0), v(22, 0, -10), v(14, 0, -20) }
    for i, egg in ipairs(Eggs.list()) do
        local off = eggOffsets[i] or v(20, 0, -22 + (i - 1) * 10)
        local x, z, c = center.X + off.X, center.Z + off.Z, EGG_COLORS[((i - 1) % #EGG_COLORS) + 1]
        local pos = v(x, groundY(x, z, y), z)
        local pad = makePad(root, "Pad_Egg_" .. egg.id, pos, c, "HUEVO", tostring(egg.cost), "BrainrotEgg")
        onTouch(pad, function(p)
            FloorPadActions.hatch(p, egg, remotes)
        end)
    end
    local extras = {
        { "Pad_UpgradeTool", -16, 12, rgb(72, 194, 255), "PICO", "+UP", "CosmicPickaxe", FloorPadActions.upgradeTool },
        { "Pad_Fuse", -16, 0, rgb(198, 102, 255), "FUSI\u{00D3}N", "x3", "CrystalCluster", FloorPadActions.fuse },
        { "Pad_Rebirth", -16, -12, rgb(255, 174, 58), "RENACER", "x2", "MeteorRock", FloorPadActions.rebirth },
    }
    for _, ex in ipairs(extras) do
        local x, z = center.X + ex[2], center.Z + ex[3]
        local pad = makePad(root, ex[1], v(x, groundY(x, z, y), z), ex[4], ex[5], ex[6], ex[7])
        onTouch(pad, function(plr)
            ex[8](plr, remotes)
        end)
    end
end

return FloorPads
