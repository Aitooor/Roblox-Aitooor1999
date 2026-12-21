--!strict
-- AAA sunny stylized daylight lighting: crisp soft shadows, real clouds, clean blue sky.

local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

return function()
    Lighting.GlobalShadows = true
    Lighting.ShadowSoftness = 0.25
    Lighting.ClockTime = 10.5
    Lighting.GeographicLatitude = 32
    Lighting.Brightness = 2.6
    Lighting.ExposureCompensation = 0.05
    Lighting.Ambient = Color3.fromRGB(118, 134, 158)
    Lighting.OutdoorAmbient = Color3.fromRGB(142, 162, 188)
    Lighting.ColorShift_Top = Color3.fromRGB(255, 244, 214)
    Lighting.ColorShift_Bottom = Color3.fromRGB(128, 152, 182)
    Lighting.EnvironmentDiffuseScale = 0.85
    Lighting.EnvironmentSpecularScale = 0.65

    local sky = Lighting:FindFirstChildOfClass("Sky") or Instance.new("Sky")
    sky.StarCount = 0
    sky.CelestialBodiesShown = true
    sky.SunAngularSize = 16
    sky.Parent = Lighting

    local atmo = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
    atmo.Density, atmo.Offset = 0.22, 0.25
    atmo.Color = Color3.fromRGB(186, 224, 255)
    atmo.Decay = Color3.fromRGB(126, 178, 245)
    atmo.Glare, atmo.Haze, atmo.Parent = 0.14, 0.4, Lighting

    local bloom = Lighting:FindFirstChildOfClass("BloomEffect") or Instance.new("BloomEffect")
    bloom.Intensity, bloom.Size, bloom.Threshold, bloom.Parent = 0.10, 14, 1.9, Lighting

    local rays = Lighting:FindFirstChildOfClass("SunRaysEffect") or Instance.new("SunRaysEffect")
    rays.Intensity, rays.Spread, rays.Parent = 0.08, 0.65, Lighting

    local cc = Lighting:FindFirstChildOfClass("ColorCorrectionEffect") or Instance.new("ColorCorrectionEffect")
    cc.Saturation, cc.Contrast, cc.Brightness = 0.14, 0.08, 0.02
    cc.TintColor = Color3.new(1, 1, 1)
    cc.Parent = Lighting

    local clouds = Workspace.Terrain:FindFirstChildOfClass("Clouds") or Instance.new("Clouds")
    clouds.Cover, clouds.Density = 0.52, 0.65
    clouds.Color = Color3.fromRGB(255, 255, 255)
    clouds.Parent = Workspace.Terrain
end
