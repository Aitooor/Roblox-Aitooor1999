--!strict
return function(char: Model, auraColor: { number })
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then
        return
    end
    local existing = hrp:FindFirstChild("AvatarAura")
    if existing then
        existing:Destroy()
    end
    local emitter = Instance.new("ParticleEmitter")
    emitter.Name = "AvatarAura"
    emitter.Rate = 10
    emitter.Lifetime = NumberRange.new(0.6, 1.1)
    emitter.Speed = NumberRange.new(1.5, 3)
    emitter.Size = NumberSequence.new(0.35, 0)
    emitter.Color = ColorSequence.new(Color3.fromRGB(auraColor[1], auraColor[2], auraColor[3]))
    emitter.LightEmission = 0.8
    emitter.Parent = hrp
end
