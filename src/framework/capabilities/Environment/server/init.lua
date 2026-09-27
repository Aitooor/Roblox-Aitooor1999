--!strict
-- Environment (server): applies the lighting spec and drives the day/night cycle.
-- Everything it touches lives under Lighting, so no world part is hand-placed.

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local DayCycle = require(ReplicatedStorage.Framework.Capabilities.Environment.DayCycle)
local Spec = require(ReplicatedStorage.Framework.Capabilities.Environment.Spec)

local Environment = { Id = "Environment" }

local function applyPhase(elapsed: number, spec: Spec.Spec)
    local phase = DayCycle.phase(elapsed, spec.DayLengthSeconds)
    Lighting.ClockTime = phase.clockTime

    local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
    if atmosphere then
        local daytime = 1 - phase.nightness
        atmosphere.Color = Color3.fromRGB(
            DayCycle.mix(spec.Night.Atmosphere[1], spec.Day.Atmosphere[1], daytime),
            DayCycle.mix(spec.Night.Atmosphere[2], spec.Day.Atmosphere[2], daytime),
            DayCycle.mix(spec.Night.Atmosphere[3], spec.Day.Atmosphere[3], daytime)
        )
        atmosphere.Density = DayCycle.mix(spec.Night.Density, spec.Day.Density, daytime)
    end
end

function Environment.Init(ctx: any): any
    local spec = Spec.normalise(ctx.Config)
    Lighting.LightingStyle = Enum.LightingStyle.Realistic
    Lighting.Brightness = 2

    local atmosphere = Instance.new("Atmosphere")
    atmosphere.Haze = 1.2
    atmosphere.Glare = 0.2
    atmosphere.Parent = Lighting

    local bloom = Instance.new("BloomEffect")
    bloom.Intensity = spec.Bloom
    bloom.Size = 24
    bloom.Threshold = 1.1
    bloom.Parent = Lighting

    local correction = Instance.new("ColorCorrectionEffect")
    correction.Brightness = spec.Correction.Brightness
    correction.Contrast = spec.Correction.Contrast
    correction.Saturation = spec.Correction.Saturation
    correction.Parent = Lighting

    local rays = Instance.new("SunRaysEffect")
    rays.Intensity = 0.08
    rays.Spread = 0.9
    rays.Parent = Lighting

    applyPhase(0, spec)

    return { spec = spec, started = os.clock() }
end

function Environment.Start(_ctx: any, api: any)
    local spec = api.spec
    local started = api.started
    RunService.Heartbeat:Connect(function()
        applyPhase(os.clock() - started, spec)
    end)
end

return Environment
