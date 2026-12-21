--!strict
local lighting = game:GetService("Lighting")
return function()
    lighting.ClockTime = 16.6
    lighting.Brightness = 2.6
    lighting.OutdoorAmbient = Color3.fromRGB(148, 138, 198)
    lighting.Ambient = Color3.fromRGB(98, 92, 148)
    lighting.EnvironmentDiffuseScale = 0.75
    lighting.EnvironmentSpecularScale = 0.6
    local sky = lighting:FindFirstChildOfClass("Sky") or Instance.new("Sky")
    sky.StarCount, sky.CelestialBodiesShown, sky.Parent = 3000, true, lighting
    local atmosphere = lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
    atmosphere.Density, atmosphere.Offset = 0.22, 0.25
    atmosphere.Color = Color3.fromRGB(196, 178, 255)
    atmosphere.Decay = Color3.fromRGB(255, 162, 218)
    atmosphere.Glare, atmosphere.Haze, atmosphere.Parent = 0.25, 1.2, lighting
    local bloom = lighting:FindFirstChildOfClass("BloomEffect") or Instance.new("BloomEffect")
    bloom.Intensity, bloom.Size, bloom.Threshold, bloom.Parent = 0.24, 20, 1.25, lighting
    local rays = lighting:FindFirstChildOfClass("SunRaysEffect") or Instance.new("SunRaysEffect")
    rays.Intensity, rays.Spread, rays.Parent = 0.14, 0.75, lighting
    local cc = lighting:FindFirstChildOfClass("ColorCorrectionEffect") or Instance.new("ColorCorrectionEffect")
    cc.Saturation, cc.Contrast, cc.Brightness, cc.Parent = 0.22, 0.08, 0.04, lighting
end
