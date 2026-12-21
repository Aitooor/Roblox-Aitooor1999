--!strict
-- Spawns 3D stylized crystal meteors in Zone 1 (Pradera, 1x) and Zone 2 (Canon Cristal, 3x).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local Workspace = game:GetService("Workspace")

local Mutations = require(ReplicatedStorage.Games.GrowBrainrotEgg.Mutations)
local AnchorUtil = require(script.Parent.AnchorUtil)
local Events = require(script.Parent.RetentionEvents)

local rng = Random.new()

local function attachCrystalMesh(parent: BasePart, tint: Color3)
    local palette = ServerStorage:FindFirstChild("MapPalette")
    local tpl = if palette then palette:FindFirstChild("HeroCrystalMeteor") else nil
    if not (tpl and tpl:IsA("Model")) then
        return
    end
    local visual = tpl:Clone()
    visual.Name = "CrystalMesh"
    for _, d in ipairs(visual:GetDescendants()) do
        if d:IsA("BasePart") then
            d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery = true, false, false, false
            d.Color = Color3.new(1, 1, 1):Lerp(tint, 0.72)
        end
    end
    local hl = Instance.new("Highlight")
    hl.FillColor, hl.OutlineColor = tint, Color3.new(1, 1, 1)
    hl.FillTransparency, hl.OutlineTransparency, hl.Parent = 0.55, 0.15, visual
    local light = Instance.new("PointLight")
    light.Color, light.Brightness, light.Range, light.Parent = tint, 1.8, 14, parent
    visual:PivotTo(parent.CFrame)
    visual.Parent = parent
    parent.Transparency = 1
end

local function attachHpBar(parent: BasePart, maxHp: number, color: Color3)
    local bb = Instance.new("BillboardGui")
    bb.Name, bb.Size, bb.StudsOffset, bb.MaxDistance = "HpBar", UDim2.fromScale(4.6, 0.7), Vector3.new(0, 4.2, 0), 42
    bb.Parent = parent
    local bg = Instance.new("Frame")
    bg.Size, bg.BackgroundColor3, bg.BorderSizePixel, bg.Parent =
        UDim2.fromScale(1, 1), Color3.fromRGB(22, 16, 48), 0, bb
    local corner = Instance.new("UICorner")
    corner.CornerRadius, corner.Parent = UDim.new(0.5, 0), bg
    local fill = Instance.new("Frame")
    fill.Name, fill.Size, fill.BackgroundColor3, fill.BorderSizePixel, fill.Parent =
        "Fill", UDim2.fromScale(1, 1), color, 0, bg
    local fc = Instance.new("UICorner")
    fc.CornerRadius, fc.Parent = UDim.new(0.5, 0), fill
    local lbl = Instance.new("TextLabel")
    lbl.Name, lbl.Size, lbl.BackgroundTransparency = "Txt", UDim2.fromScale(1, 1), 1
    lbl.Font, lbl.TextScaled, lbl.TextColor3 = Enum.Font.GothamBlack, true, Color3.new(1, 1, 1)
    lbl.TextStrokeTransparency, lbl.Text, lbl.Parent = 0.25, tostring(maxHp), bg
end

return function(idx: number): (BasePart, any)
    local world = Workspace:FindFirstChild("BrainrotWorld") or Workspace
    local folder = world:FindFirstChild("MeadowMeteors") or Instance.new("Folder")
    folder.Name, folder.Parent = "MeadowMeteors", world
    local isCrystal = idx > 6
    local localIdx = if isCrystal then idx - 6 else idx
    local base = if isCrystal
        then AnchorUtil.pos("CrystalCenter", Vector3.new(0, 2.2, -218))
        else AnchorUtil.pos("MeadowCenter", Vector3.new(0, 2.2, -118))
    local ang = ((localIdx - 1) / 6) * math.pi * 2 + 0.45
    local radius = if isCrystal then 22 else 24
    local x, z = base.X + math.cos(ang) * radius, base.Z + math.sin(ang) * radius
    local pos = Vector3.new(x, AnchorUtil.surfaceY(x, z, base.Y) + 2.6, z)
    local mut = Mutations.roll(function()
        return rng:NextNumber()
    end, if isCrystal then 2 else 1, Events.currentBonus())
    local tint = Color3.fromRGB(mut.color[1], mut.color[2], mut.color[3])
    local part = Instance.new("Part")
    part.Name, part.Shape, part.Size = "MeadowMeteor_" .. tostring(idx), Enum.PartType.Ball, Vector3.one * 5.2
    part.Position, part.Anchored, part.Color, part.Material = pos, true, tint, Enum.Material.Neon
    part:SetAttribute("IsMeteor", true)
    part:SetAttribute("ZoneMult", if isCrystal then 3 else 1)
    part.Parent = folder
    attachCrystalMesh(part, tint)
    local maxHp = math.floor((if isCrystal then 90 else 28) * mut.mult)
    attachHpBar(part, maxHp, tint)
    return part,
        {
            hp = maxHp,
            maxHp = maxHp,
            mutId = mut.id,
            plot = nil,
            isBoss = false,
            isMeadow = true,
            zoneMult = if isCrystal then 3 else 1,
            idx = idx,
        }
end
