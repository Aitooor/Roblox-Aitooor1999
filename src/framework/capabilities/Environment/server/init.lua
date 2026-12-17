--!strict
-- Environment (server): applies the lighting spec and drives the day/night cycle.
-- Everything it touches lives under Lighting, so no world part is hand-placed. It
-- reuses an effect that is already there instead of stacking a duplicate.

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local DayCycle = require(ReplicatedStorage.Framework.Capability.Environment.DayCycle)
local Spec = require(ReplicatedStorage.Framework.Capability.Environment.Spec)

local Environment = { Id = "Environment" }

local function mixChannels(night: { number }, day: { number }, daytime: number): Color3
    return Color3.fromRGB(
        DayCycle.mix(night[1], day[1], daytime),
        DayCycle.mix(night[2], day[2], daytime),
        DayCycle.mix(night[3], day[3], daytime)
    )
end

local function applyPhase(elapsed: number, spec: Spec.Spec, atmosphere: Atmosphere, rays: SunRaysEffect?)
    local clockOffset = (spec.Day.ClockTime - 12) % 24
    local shiftedElapsed = elapsed + (clockOffset / 24) * spec.DayLengthSeconds
    local phase = DayCycle.phase(shiftedElapsed, spec.DayLengthSeconds)
    local daytime = 1 - phase.nightness

    Lighting.ClockTime = phase.clockTime
    Lighting.Brightness = DayCycle.mix(1.15, 2.35, daytime)
    Lighting.ExposureCompensation = DayCycle.mix(-0.1, 0.08, daytime)
    Lighting.EnvironmentDiffuseScale = DayCycle.mix(0.45, 0.75, daytime)
    Lighting.EnvironmentSpecularScale = DayCycle.mix(0.5, 0.85, daytime)

    local ambientColor = mixChannels(spec.Night.Ambient, spec.Day.Ambient, daytime)
    Lighting.Ambient = ambientColor
    Lighting.OutdoorAmbient = ambientColor

    local atmoColor = mixChannels(spec.Night.Atmosphere, spec.Day.Atmosphere, daytime)
    atmosphere.Color = atmoColor
    atmosphere.Decay = Color3.new(atmoColor.R * 0.55, atmoColor.G * 0.45, atmoColor.B * 0.5)
    atmosphere.Density = DayCycle.mix(spec.Night.Density, spec.Day.Density, daytime)
    atmosphere.Haze = DayCycle.mix(1.75, 1.05, daytime)
    atmosphere.Glare = DayCycle.mix(0.08, 0.32, daytime)

    if rays then
        rays.Intensity = DayCycle.mix(0.02, 0.12, daytime)
    end
end

function Environment.Init(ctx: any): any
    local spec = Spec.normalise(ctx.Config)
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

    applyPhase(0, spec, atmosphere, rays)

    return { spec = spec, started = os.clock(), atmosphere = atmosphere, rays = rays, connection = nil }
end

function Environment.Start(_ctx: any, api: any)
    local spec = api.spec
    local atmosphere = api.atmosphere
    local rays = api.rays
    local started = api.started
    api.connection = RunService.Heartbeat:Connect(function()
        applyPhase(os.clock() - started, spec, atmosphere, rays)
    end)
end

function Environment.Destroy(_ctx: any, api: any)
    if api.connection then
        api.connection:Disconnect()
        api.connection = nil
    end
end

return Environment
