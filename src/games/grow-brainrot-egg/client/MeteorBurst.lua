--!strict
local Debris = game:GetService("Debris")
local mutations = require(game:GetService("ReplicatedStorage").Games.GrowBrainrotEgg.Mutations)

return function(position: Vector3, id: string, broken: boolean)
    local cam = workspace.CurrentCamera
    if not cam or (cam.CFrame.Position - position).Magnitude > 120 then
        return
    end
    local spec = mutations.byId(id) or mutations.list()[1]
    local c = spec.color
    local origin = Instance.new("Attachment")
    origin.Parent = workspace.Terrain
    origin.WorldPosition = position + Vector3.yAxis
    local sparks = Instance.new("ParticleEmitter")
    sparks.Rate = 0
    sparks.Texture = "rbxasset://textures/particles/sparkles_main.dds"
    sparks.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(c[1], c[2], c[3]))
    sparks.LightEmission = 1
    sparks.SpreadAngle = Vector2.new(180, 180)
    sparks.Lifetime = NumberRange.new(0.28, 0.65)
    sparks.Speed = if broken then NumberRange.new(12, 26) else NumberRange.new(6, 11)
    sparks.Size = NumberSequence.new(if broken then 1.4 else 0.6, 0)
    sparks.Acceleration = Vector3.new(0, -24, 0)
    sparks.Drag = 2
    sparks.Parent = origin
    sparks:Emit(if broken then 42 else 8)
    Debris:AddItem(origin, 1)
end
