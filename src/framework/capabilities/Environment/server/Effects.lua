--!strict
-- Ensures the Lighting post-processing and Atmosphere instances exist without duplicating them.

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Spec = require(ReplicatedStorage.Framework.Capability.Environment.Spec)

export type LightingEffects = {
    atmosphere: Atmosphere,
    rays: SunRaysEffect,
}

local Effects = {}

function Effects.setup(spec: Spec.Spec): LightingEffects
    pcall(function()
        Lighting.LightingStyle = Enum.LightingStyle.Realistic
    end)
    Lighting.GlobalShadows = true
    Lighting.Brightness = 2

    local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
    atmosphere.Haze = 1.2
    atmosphere.Glare = 0.2
    atmosphere.Parent = Lighting

    local bloom = Lighting:FindFirstChildOfClass("BloomEffect") or Instance.new("BloomEffect")
    bloom.Intensity = spec.Bloom
    bloom.Size = 28
    bloom.Threshold = 0.95
    bloom.Parent = Lighting

    local correction = Lighting:FindFirstChildOfClass("ColorCorrectionEffect") or Instance.new("ColorCorrectionEffect")
    correction.Brightness = spec.Correction.Brightness
    correction.Contrast = spec.Correction.Contrast
    correction.Saturation = spec.Correction.Saturation
    correction.Parent = Lighting

    local rays = Lighting:FindFirstChildOfClass("SunRaysEffect") or Instance.new("SunRaysEffect")
    rays.Intensity = 0.08
    rays.Spread = 0.9
    rays.Parent = Lighting

    return {
        atmosphere = atmosphere,
        rays = rays,
    }
end

return Effects
