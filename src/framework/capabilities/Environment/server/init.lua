--!strict
-- Environment (server): applies the lighting spec and drives the day/night cycle.
-- Everything it touches lives under Lighting, so no world part is hand-placed. It
-- reuses an effect that is already there instead of stacking a duplicate.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Spec = require(ReplicatedStorage.Framework.Capability.Environment.Spec)

local Effects = require(script.Effects)
local PhaseApplier = require(script.PhaseApplier)

local Environment = { Id = "Environment" }

function Environment.Init(ctx: any): any
    local spec = Spec.normalise(ctx.Config)
    local effects = Effects.setup(spec)

    PhaseApplier.apply(0, spec, effects.atmosphere, effects.rays)

    return {
        spec = spec,
        started = os.clock(),
        atmosphere = effects.atmosphere,
        rays = effects.rays,
        connection = nil,
    }
end

function Environment.Start(_ctx: any, api: any)
    local spec = api.spec
    local atmosphere = api.atmosphere
    local rays = api.rays
    local started = api.started
    api.connection = RunService.Heartbeat:Connect(function()
        PhaseApplier.apply(os.clock() - started, spec, atmosphere, rays)
    end)
end

function Environment.Destroy(_ctx: any, api: any)
    if api.connection then
        api.connection:Disconnect()
        api.connection = nil
    end
end

return Environment
