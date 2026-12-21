--!strict
-- Physical floor pads for zero-menu gameplay: 5 Egg Hatch pads, Upgrade Tool, Fuse, Rebirth.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Eggs = require(ReplicatedStorage.Games.GrowBrainrotEgg.Eggs)
local FloorPadActions = require(script.Parent.FloorPadActions)
local MeshHelper = require(script.Parent.MeshHelper)

local FloorPads = {}
local v, rgb = Vector3.new, Color3.fromRGB
local debounce: { [Player]: number } = setmetatable({}, { __mode = "k" }) :: any

local function makePad(root: Folder, name: string, pos: Vector3, c: Color3, title: string, sub: string, mesh: string?)
    local pad = Instance.new("Part")
    pad.Name, pad.Size, pad.Anchored = name, v(6.4, 0.45, 6.4), true
    pad.Position, pad.Color, pad.Material = pos, c, Enum.Material.SmoothPlastic
    pad.Parent = root
    local sg = Instance.new("SurfaceGui")
    sg.Face, sg.AlwaysOnTop, sg.Parent = Enum.NormalId.Top, false, pad
    local lbl = Instance.new("TextLabel")
    lbl.Size, lbl.BackgroundTransparency = UDim2.fromScale(0.92, 0.85), 1
    lbl.Position, lbl.Font, lbl.TextScaled = UDim2.fromScale(0.04, 0.08), Enum.Font.GothamBlack, true
    lbl.TextColor3, lbl.TextStrokeTransparency = Color3.new(1, 1, 1), 0.15
    lbl.Text, lbl.Parent = title .. "\n" .. sub, sg
    if mesh then
        MeshHelper.clone(mesh, pad, CFrame.new(pos + v(0, 2.3, 0)), nil, 0.72)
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
    local y = 2.45
    for i, egg in ipairs(Eggs.list()) do
        local pos = v(center.X + 18, y, center.Z - 16 + (i - 1) * 8)
        local pad =
            makePad(root, "Pad_Egg_" .. egg.id, pos, rgb(76, 206, 128), "EGG", tostring(egg.cost), "BrainrotEgg")
        onTouch(pad, function(plr)
            FloorPadActions.hatch(plr, egg, remotes)
        end)
    end
    local upPad = makePad(
        root,
        "Pad_UpgradeTool",
        v(center.X - 16, y, center.Z + 4),
        rgb(64, 178, 248),
        "PICKAXE",
        "UPGRADE",
        "CosmicPickaxe"
    )
    onTouch(upPad, function(plr)
        FloorPadActions.upgradeTool(plr, remotes)
    end)
    local fusePad = makePad(
        root,
        "Pad_Fuse",
        v(center.X - 16, y, center.Z - 8),
        rgb(188, 92, 248),
        "FUSE x3",
        "AUTO",
        "CrystalCluster"
    )
    onTouch(fusePad, function(plr)
        FloorPadActions.fuse(plr, remotes)
    end)
    local rebPad = makePad(
        root,
        "Pad_Rebirth",
        v(center.X, y, center.Z - 24),
        rgb(248, 162, 52),
        "REBIRTH",
        "x2 BOOST",
        "MeteorRock"
    )
    onTouch(rebPad, function(plr)
        FloorPadActions.rebirth(plr, remotes)
    end)
end

return FloorPads
