--!strict
-- ScreenJuice (client): listens for Pulse remotes and exposes local play/comboPitch helpers.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Presets = require(ReplicatedStorage.Framework.Capability.ScreenJuice.Presets)
local JuiceFx = require(script.JuiceFx)

local ScreenJuice = { Id = "ScreenJuice" }
local DEFINITION = { Folder = "ScreenJuice", Events = { "Pulse" }, Functions = { "Ping" } }

function ScreenJuice.Init(ctx: any): any
    local remotes = ctx.Remotes.client(DEFINITION)
    local pulseEvent = remotes.Pulse :: RemoteEvent
    local fx = JuiceFx.create()

    local function play(presetName: string, overrides: any?)
        local pulse = Presets.buildPulse(ctx.Config, presetName, overrides)
        if pulse.enabled then
            JuiceFx.play(fx, pulse)
        end
    end

    local conn = pulseEvent.OnClientEvent:Connect(function(payload: any)
        if type(payload) == "table" and payload.enabled ~= false then
            JuiceFx.play(fx, payload)
        end
    end)

    return {
        play = play,
        comboPitch = Presets.comboPitch,
        fx = fx,
        connection = conn,
    }
end

function ScreenJuice.Destroy(_ctx: any, api: any)
    if api.connection then
        api.connection:Disconnect()
        api.connection = nil
    end
    if api.fx then
        JuiceFx.destroy(api.fx)
        api.fx = nil
    end
end

return ScreenJuice
