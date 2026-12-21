--!strict
-- Sleek glowing circular interaction rings anchored to MapAnchors (nearby-only signs, MaxDistance=28).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Eggs = require(ReplicatedStorage.Games.GrowBrainrotEgg.Eggs)
local attachPrompts = require(script.Parent.EggPrompts)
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

local function anchorPos(name: string, fallback: Vector3): Vector3
    local anchors = Workspace:FindFirstChild("MapAnchors")
    local mk = if anchors then anchors:FindFirstChild(name) else nil
    if mk and mk:IsA("BasePart") then
        return mk.Position
    end
    local rp = RaycastParams.new()
    rp.FilterType, rp.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { Workspace.Terrain }
    local hit = Workspace:Raycast(v(fallback.X, 60, fallback.Z), v(0, -120, 0), rp)
    return if hit then hit.Position + v(0, 0.15, 0) else fallback
end

local function makeRing(root: Folder, name: string, pos: Vector3, c: Color3, title: string, sub: string, mesh: string?)
    local rot = CFrame.Angles(0, 0, math.pi / 2)
    local rim = Instance.new("Part")
    rim.Name, rim.Shape, rim.Size, rim.Anchored = name .. "_Rim", Enum.PartType.Cylinder, v(0.22, 6.2, 6.2), true
    rim.CFrame, rim.Color, rim.Material = CFrame.new(pos) * rot, c, Enum.Material.Neon
    rim.CanCollide, rim.CanTouch, rim.CanQuery, rim.Parent = false, false, false, root
    local pad = Instance.new("Part")
    pad.Name, pad.Shape, pad.Size, pad.Anchored = name, Enum.PartType.Cylinder, v(0.32, 5.4, 5.4), true
    pad.CFrame, pad.Color, pad.Material =
        CFrame.new(pos) * rot, c:Lerp(rgb(28, 32, 52), 0.45), Enum.Material.SmoothPlastic
    pad.Transparency, pad.Parent = 0.25, root
    local bb = Instance.new("BillboardGui")
    bb.Size, bb.StudsOffset, bb.MaxDistance, bb.Parent = UDim2.fromOffset(170, 38), v(0, 4.6, 0), 28, pad
    local bl = Instance.new("TextLabel")
    bl.Size, bl.BackgroundColor3, bl.BackgroundTransparency = UDim2.fromScale(1, 1), rgb(20, 16, 48), 0.12
    bl.Font, bl.TextScaled, bl.Text = Enum.Font.GothamBlack, true, title .. " " .. sub
    bl.TextColor3, bl.Parent = c:Lerp(Color3.new(1, 1, 1), 0.35), bb
    local uc, us = Instance.new("UICorner"), Instance.new("UIStroke")
    uc.CornerRadius, uc.Parent, us.Color, us.Thickness, us.Parent = UDim.new(0.45, 0), bl, c, 2, bl
    if mesh then
        MeshHelper.clone(mesh, pad, CFrame.new(pos + v(0, 2.2, 0)), c, 0.85)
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
    local eggOffsets = { v(38, 6.2, 22), v(44, 6.2, 11), v(46, 6.2, 0), v(44, 6.2, -11), v(38, 6.2, -22) }
    for i, egg in ipairs(Eggs.list()) do
        local pos = anchorPos("Pad_Egg_" .. i, eggOffsets[i] or center + v(40, 0, -22 + (i - 1) * 10))
        local c = EGG_COLORS[((i - 1) % #EGG_COLORS) + 1]
        local pad = makeRing(root, "Pad_Egg_" .. egg.id, pos, c, "HUEVO", tostring(egg.cost), "BrainrotEgg")
        attachPrompts(pad, egg.id, egg.cost, function(p, count)
            FloorPadActions.hatch(p, egg, remotes, count)
        end)
        onTouch(pad, function(p)
            FloorPadActions.hatch(p, egg, remotes, 1)
        end)
    end
    local extras = {
        { "Pad_UpgradeTool", v(-33.5, 6.2, -18), rgb(72, 194, 255), "PICO", "+UP", nil, FloorPadActions.upgradeTool },
        { "Pad_Fuse", v(-33.5, 6.2, 10), rgb(198, 102, 255), "FUSI\u{00D3}N", "x3", nil, FloorPadActions.fuse },
        { "Pad_Rebirth", v(-33.5, 6.2, 24), rgb(255, 174, 58), "RENACER", "x2", nil, FloorPadActions.rebirth },
    }
    for _, ex in ipairs(extras) do
        local pos = anchorPos(ex[1], ex[2])
        local pad = makeRing(root, ex[1], pos, ex[3], ex[4], ex[5], ex[6])
        onTouch(pad, function(plr)
            ex[7](plr, remotes)
        end)
    end
end

return FloorPads
