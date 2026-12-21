--!strict
local lighting = game:GetService("Lighting")
return function()
    lighting.ClockTime = 20.5
    lighting.Brightness = 2
    lighting.OutdoorAmbient = Color3.fromRGB(114, 110, 164)
    lighting.EnvironmentDiffuseScale = 0.55
    local sky = lighting:FindFirstChildOfClass("Sky") or Instance.new("Sky")
    sky.StarCount = 3000
    sky.CelestialBodiesShown = true
    sky.Parent = lighting
    local atmosphere = lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
    atmosphere.Density = 0.18
    atmosphere.Offset = 0.15
    atmosphere.Color = Color3.fromRGB(161, 168, 238)
    atmosphere.Decay = Color3.fromRGB(102, 62, 165)
    atmosphere.Haze = 0.6
    atmosphere.Parent = lighting
    local bloom = lighting:FindFirstChildOfClass("BloomEffect") or Instance.new("BloomEffect")
    bloom.Intensity = 0.28
    bloom.Size = 18
    bloom.Threshold = 1.3
    bloom.Parent = lighting
end
