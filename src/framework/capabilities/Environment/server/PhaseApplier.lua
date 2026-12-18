--!strict
-- Computes the current day/night phase and applies interpolated lighting & atmosphere values.

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DayCycle = require(ReplicatedStorage.Framework.Capability.Environment.DayCycle)
local Spec = require(ReplicatedStorage.Framework.Capability.Environment.Spec)

local PhaseApplier = {}

local function mixChannels(night: { number }, day: { number }, daytime: number): Color3
    return Color3.fromRGB(
        DayCycle.mix(night[1], day[1], daytime),
        DayCycle.mix(night[2], day[2], daytime),
        DayCycle.mix(night[3], day[3], daytime)
    )
end

function PhaseApplier.apply(elapsed: number, spec: Spec.Spec, atmosphere: Atmosphere, rays: SunRaysEffect?)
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

return PhaseApplier
