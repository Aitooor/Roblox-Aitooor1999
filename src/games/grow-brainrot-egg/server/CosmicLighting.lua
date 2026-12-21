--!strict
-- Bright magical daylight atmosphere with clouds, sun rays, and vibrant color grading.

local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

return function()
    Lighting.ClockTime = 11.2
    Lighting.Brightness = 3.1
    Lighting.OutdoorAmbient = Color3.fromRGB(162, 178, 214)
    Lighting.Ambient = Color3.fromRGB(122, 136, 174)
    Lighting.EnvironmentDiffuseScale = 0.85
    Lighting.EnvironmentSpecularScale = 0.65

    local sky = Lighting:FindFirstChildOfClass("Sky") or Instance.new("Sky")
    sky.StarCount, sky.CelestialBodiesShown, sky.Parent = 1200, true, Lighting

    local atmo = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
    atmo.Density, atmo.Offset = 0.2, 0.28
    atmo.Color = Color3.fromRGB(198, 224, 255)
    atmo.Decay = Color3.fromRGB(164, 198, 255)
    atmo.Glare, atmo.Haze, atmo.Parent = 0.18, 0.8, Lighting

    local bloom = Lighting:FindFirstChildOfClass("BloomEffect") or Instance.new("BloomEffect")
    bloom.Intensity, bloom.Size, bloom.Threshold, bloom.Parent = 0.2, 18, 1.35, Lighting

    local rays = Lighting:FindFirstChildOfClass("SunRaysEffect") or Instance.new("SunRaysEffect")
    rays.Intensity, rays.Spread, rays.Parent = 0.12, 0.7, Lighting

    local cc = Lighting:FindFirstChildOfClass("ColorCorrectionEffect") or Instance.new("ColorCorrectionEffect")
    cc.Saturation, cc.Contrast, cc.Brightness, cc.Parent = 0.24, 0.08, 0.03, Lighting

    local clouds = Workspace.Terrain:FindFirstChildOfClass("Clouds") or Instance.new("Clouds")
    clouds.Cover, clouds.Density = 0.48, 0.62
    clouds.Color = Color3.fromRGB(255, 248, 255)
    clouds.Parent = Workspace.Terrain
end
