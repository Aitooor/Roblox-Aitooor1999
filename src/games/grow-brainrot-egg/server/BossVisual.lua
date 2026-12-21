--!strict
-- Sculpted Mega-Meteor Boss hitbox using HeroBossMeteor 3D mesh, plasma rings, embers, and glow.

local ServerStorage = game:GetService("ServerStorage")
local Workspace = game:GetService("Workspace")
local MeshHelper = require(script.Parent.MeshHelper)

local BossVisual = {}
local rgb, v = Color3.fromRGB, Vector3.new

local function addPlasmaRing(parent: BasePart, name: string, radius: number, color: Color3, tilt: CFrame)
    local segs = 16
    local segLen = (2 * math.pi * radius) / segs * 1.08
    for i = 1, segs do
        local ang = ((i - 1) / segs) * math.pi * 2
        local seg = Instance.new("Part")
        seg.Name, seg.Size = name .. "_" .. tostring(i), v(0.45, 0.45, segLen)
        seg.Color, seg.Material, seg.Transparency = color, Enum.Material.Neon, 0.18
        seg.Anchored, seg.CanCollide, seg.CanTouch, seg.CanQuery = true, false, false, false
        seg.CFrame = parent.CFrame * (tilt * CFrame.Angles(0, ang, 0) * CFrame.new(radius, 0, 0))
        seg.Parent = parent
    end
end

local function addEmbers(parent: BasePart)
    local light = Instance.new("PointLight")
    light.Color, light.Brightness, light.Range, light.Parent = rgb(255, 92, 192), 2.8, 42, parent
    local emit = Instance.new("ParticleEmitter")
    emit.Rate, emit.Lifetime = 24, NumberRange.new(0.8, 1.6)
    emit.Speed, emit.SpreadAngle = NumberRange.new(3.5, 8), Vector2.new(180, 180)
    emit.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.9), NumberSequenceKeypoint.new(1, 0) })
    emit.Color = ColorSequence.new(rgb(255, 214, 72), rgb(255, 62, 168))
    emit.LightEmission, emit.Parent = 1, parent
end

local function attachBossMesh(parent: BasePart): boolean
    local palette = ServerStorage:FindFirstChild("MapPalette")
    local tpl = if palette then palette:FindFirstChild("HeroBossMeteor") else nil
    if tpl and tpl:IsA("Model") then
        local m = tpl:Clone()
        m.Name = "BossMesh"
        for _, d in ipairs(m:GetDescendants()) do
            if d:IsA("BasePart") then
                d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery = true, false, false, false
            end
        end
        m:PivotTo(parent.CFrame)
        m.Parent = parent
        return true
    end
    return MeshHelper.clone("MeteorRock", parent, parent.CFrame, nil, 2.4) ~= nil
end

function BossVisual.create(center: Vector3): BasePart
    local part = Instance.new("Part")
    part.Name, part.Shape, part.Size = "MegaMeteorBoss", Enum.PartType.Ball, v(14, 14, 14)
    part.Position, part.Anchored, part.Transparency = center + v(0, 8.2, 0), true, 1
    part:SetAttribute("IsMeteor", true)
    part:SetAttribute("IsBoss", true)
    part.Parent = Workspace
    if not attachBossMesh(part) then
        part.Transparency, part.Material, part.Color = 0, Enum.Material.Slate, rgb(76, 62, 92)
    end
    addPlasmaRing(part, "PlasmaRingA", 10.6, rgb(255, 86, 198), CFrame.Angles(0.32, 0, 0.25))
    addPlasmaRing(part, "PlasmaRingB", 12.2, rgb(82, 232, 255), CFrame.Angles(-0.38, 0.65, -0.2))
    addEmbers(part)
    return part
end

return BossVisual
