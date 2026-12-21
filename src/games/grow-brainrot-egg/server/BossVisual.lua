--!strict
-- Sculpted Mega-Meteor Boss hitbox + crystal rock mesh, hollow plasma rings, embers, and glow.

local Workspace = game:GetService("Workspace")
local MeshHelper = require(script.Parent.MeshHelper)

local BossVisual = {}
local rgb, v = Color3.fromRGB, Vector3.new

local function addPlasmaRing(parent: BasePart, name: string, radius: number, color: Color3, tilt: CFrame)
    local segs = 16
    local segLen = (2 * math.pi * radius) / segs * 1.08
    for i = 1, segs do
        local ang = ((i - 1) / segs) * math.pi * 2
        local localCf = tilt * CFrame.Angles(0, ang, 0) * CFrame.new(radius, 0, 0)
        local seg = Instance.new("Part")
        seg.Name, seg.Size = name .. "_" .. tostring(i), v(0.45, 0.45, segLen)
        seg.Color, seg.Material, seg.Transparency = color, Enum.Material.Neon, 0.15
        seg.Anchored, seg.CanCollide, seg.CanTouch, seg.CanQuery = true, false, false, false
        seg.CFrame = parent.CFrame * localCf
        seg.Parent = parent
    end
end

local function addEmbers(parent: BasePart)
    local light = Instance.new("PointLight")
    light.Color, light.Brightness, light.Range = rgb(255, 92, 192), 2.8, 38
    light.Parent = parent

    local emit = Instance.new("ParticleEmitter")
    emit.Rate, emit.Lifetime = 24, NumberRange.new(0.8, 1.6)
    emit.Speed, emit.SpreadAngle = NumberRange.new(3.5, 8), Vector2.new(180, 180)
    emit.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.9), NumberSequenceKeypoint.new(1, 0) })
    emit.Color = ColorSequence.new(rgb(255, 214, 72), rgb(255, 62, 168))
    emit.LightEmission = 1
    emit.Parent = parent
end

function BossVisual.create(center: Vector3): BasePart
    local part = Instance.new("Part")
    part.Name, part.Shape, part.Size = "MegaMeteorBoss", Enum.PartType.Ball, v(14, 14, 14)
    part.Position, part.Anchored, part.Transparency = center + v(0, 6.2, 0), true, 1
    part:SetAttribute("IsMeteor", true)
    part:SetAttribute("IsBoss", true)
    part.Parent = Workspace

    local mesh = MeshHelper.clone("MeteorRock", part, part.CFrame, rgb(255, 76, 178), 2.2)
    if not mesh then
        part.Transparency, part.Material, part.Color = 0, Enum.Material.Neon, rgb(255, 76, 178)
    end
    addPlasmaRing(part, "PlasmaRingA", 9.6, rgb(255, 86, 198), CFrame.Angles(0.32, 0, 0.25))
    addPlasmaRing(part, "PlasmaRingB", 11.2, rgb(82, 232, 255), CFrame.Angles(-0.38, 0.65, -0.2))
    addEmbers(part)
    return part
end

return BossVisual
