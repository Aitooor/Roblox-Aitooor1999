--!strict
-- Bright magical daylight atmosphere with clouds, sun rays, and vibrant color grading.

local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

return function()
    Lighting.ClockTime = 11.2
    Lighting.Brightness = 1.75
    Lighting.ExposureCompensation = -0.25
    Lighting.OutdoorAmbient = Color3.fromRGB(128, 142, 178)
    Lighting.Ambient = Color3.fromRGB(96, 108, 142)
    Lighting.EnvironmentDiffuseScale = 0.65
    Lighting.EnvironmentSpecularScale = 0.45

    local sky = Lighting:FindFirstChildOfClass("Sky") or Instance.new("Sky")
    sky.StarCount, sky.CelestialBodiesShown, sky.Parent = 1200, true, Lighting

    local atmo = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
    atmo.Density, atmo.Offset = 0.16, 0.25
    atmo.Color = Color3.fromRGB(178, 212, 248)
    atmo.Decay = Color3.fromRGB(142, 178, 242)
    atmo.Glare, atmo.Haze, atmo.Parent = 0.08, 0.5, Lighting

    local bloom = Lighting:FindFirstChildOfClass("BloomEffect") or Instance.new("BloomEffect")
    bloom.Intensity, bloom.Size, bloom.Threshold, bloom.Parent = 0.08, 14, 2.0, Lighting

    local rays = Lighting:FindFirstChildOfClass("SunRaysEffect") or Instance.new("SunRaysEffect")
    rays.Intensity, rays.Spread, rays.Parent = 0.06, 0.6, Lighting

    local cc = Lighting:FindFirstChildOfClass("ColorCorrectionEffect") or Instance.new("ColorCorrectionEffect")
    cc.Saturation, cc.Contrast, cc.Brightness, cc.Parent = 0.18, 0.1, -0.02, Lighting

    local clouds = Workspace.Terrain:FindFirstChildOfClass("Clouds") or Instance.new("Clouds")
    clouds.Cover, clouds.Density = 0.48, 0.62
    clouds.Color = Color3.fromRGB(255, 248, 255)
    clouds.Parent = Workspace.Terrain
end
