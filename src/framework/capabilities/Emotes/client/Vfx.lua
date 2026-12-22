--!strict
-- Lightweight sparkle particles and neon glow attached while an emote plays.

local Vfx = {}

function Vfx.attach(character: Model, accent: { number }): () -> ()
    local root = character:FindFirstChild("HumanoidRootPart")
    if not root or not root:IsA("BasePart") then
        return function() end
    end
    local color = Color3.fromRGB(accent[1] or 120, accent[2] or 200, accent[3] or 255)

    local emitter = Instance.new("ParticleEmitter")
    emitter.Name = "EmoteSparkles"
    emitter.Color = ColorSequence.new(color, Color3.new(1, 1, 1))
    emitter.LightEmission = 0.8
    emitter.Size = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.35),
        NumberSequenceKeypoint.new(1, 0),
    })
    emitter.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.1),
        NumberSequenceKeypoint.new(1, 1),
    })
    emitter.Lifetime = NumberRange.new(0.45, 0.7)
    emitter.Rate = 12
    emitter.Speed = NumberRange.new(2, 4.5)
    emitter.SpreadAngle = Vector2.new(180, 180)
    emitter.Parent = root

    local light = Instance.new("PointLight")
    light.Name = "EmoteGlow"
    light.Color = color
    light.Brightness = 1.6
    light.Range = 9
    light.Parent = root

    return function()
        if emitter.Parent then
            emitter:Destroy()
        end
        if light.Parent then
            light:Destroy()
        end
    end
end

return Vfx
