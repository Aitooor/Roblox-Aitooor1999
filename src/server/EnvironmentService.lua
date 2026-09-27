--!strict
-- Global lighting, sky, atmosphere and post-processing, plus a day/night cycle.
-- Everything is defined in code so the look is versioned and reproducible.

local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local Terrain = workspace.Terrain
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)

local MINUTES_PER_DAY = 24 * 60

local DAY_AMBIENT = Color3.fromRGB(80, 84, 92)
local NIGHT_AMBIENT = Color3.fromRGB(18, 20, 38)
local DAY_OUTDOOR = Color3.fromRGB(140, 148, 160)
local NIGHT_OUTDOOR = Color3.fromRGB(30, 34, 60)
local DAY_ATMOSPHERE = Color3.fromRGB(198, 214, 240)
local NIGHT_ATMOSPHERE = Color3.fromRGB(22, 26, 52)

local EnvironmentService = {}

local elapsed = 0

local function setupLighting()
    Lighting.LightingStyle = Enum.LightingStyle.Realistic
    Lighting.Brightness = 2
    Lighting.ExposureCompensation = 0
    Lighting.GlobalShadows = true
    Lighting.EnvironmentDiffuseScale = 0.6
    Lighting.EnvironmentSpecularScale = 0.4
    Lighting.Ambient = DAY_AMBIENT
    Lighting.OutdoorAmbient = DAY_OUTDOOR
    Lighting.ClockTime = 14
    Lighting.FogEnd = 100000

    local atmosphere = Instance.new("Atmosphere")
    atmosphere.Name = "Atmosphere"
    atmosphere.Density = 0.32
    atmosphere.Offset = 0.25
    atmosphere.Color = DAY_ATMOSPHERE
    atmosphere.Decay = Color3.fromRGB(106, 112, 125)
    atmosphere.Glare = 0.2
    atmosphere.Haze = 1.2
    atmosphere.Parent = Lighting

    local clouds = Instance.new("Clouds")
    clouds.Name = "Clouds"
    clouds.Enabled = true
    clouds.Cover = 0.4
    clouds.Density = 0.7
    clouds.Color = Color3.fromRGB(240, 244, 255)
    clouds.Parent = Terrain

    local colorCorrection = Instance.new("ColorCorrectionEffect")
    colorCorrection.Name = "ColorCorrection"
    colorCorrection.Brightness = 0.02
    colorCorrection.Contrast = 0.08
    colorCorrection.Saturation = 0.06
    colorCorrection.TintColor = Color3.fromRGB(255, 250, 245)
    colorCorrection.Parent = Lighting

    local bloom = Instance.new("BloomEffect")
    bloom.Name = "Bloom"
    bloom.Intensity = 0.6
    bloom.Size = 24
    bloom.Threshold = 0.95
    bloom.Parent = Lighting

    local sunRays = Instance.new("SunRaysEffect")
    sunRays.Name = "SunRays"
    sunRays.Intensity = 0.08
    sunRays.Spread = 0.9
    sunRays.Parent = Lighting
end

function EnvironmentService.Init()
    setupLighting()
end

function EnvironmentService.Start()
    RunService.Heartbeat:Connect(function(deltaTime: number)
        elapsed += deltaTime
        Lighting:SetMinutesAfterMidnight((elapsed / Config.DayLengthSeconds) * MINUTES_PER_DAY)

        local sun = Lighting:GetSunDirection()
        local dayFactor = math.clamp((sun.Y + 0.1) / 0.5, 0, 1)
        local nightFactor = 1 - dayFactor

        Lighting.Ambient = DAY_AMBIENT:Lerp(NIGHT_AMBIENT, nightFactor)
        Lighting.OutdoorAmbient = DAY_OUTDOOR:Lerp(NIGHT_OUTDOOR, nightFactor)

        local atmosphere = Lighting:FindFirstChild("Atmosphere") :: Atmosphere?
        if atmosphere then
            atmosphere.Color = DAY_ATMOSPHERE:Lerp(NIGHT_ATMOSPHERE, nightFactor)
        end
    end)
end

return EnvironmentService
