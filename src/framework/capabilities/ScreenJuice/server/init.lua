--!strict
-- ScreenJuice (server): exposes pulse(player, presetName, overrides?) and pulseAll(presetName, overrides?).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Presets = require(ReplicatedStorage.Framework.Capability.ScreenJuice.Presets)

local ScreenJuice = { Id = "ScreenJuice" }
local DEFINITION = { Folder = "ScreenJuice", Events = { "Pulse" }, Functions = { "Ping" } }

function ScreenJuice.Init(ctx: any): any
    local cfg = Presets.normalise(ctx.Config)
    local remotes = ctx.Remotes.server(DEFINITION)
    local pulseEvent = remotes.Pulse :: RemoteEvent
    local pingFn = remotes.Ping :: RemoteFunction

    pingFn.OnServerInvoke = function(_player: Player): boolean
        return true
    end

    local function pulse(player: Player, presetName: string, overrides: any?)
        if not cfg.Enabled or not player or not player:IsA("Player") then
            return
        end
        local payload = Presets.buildPulse(ctx.Config, presetName, overrides)
        if payload.enabled then
            pulseEvent:FireClient(player, payload)
        end
    end

    local function pulseAll(presetName: string, overrides: any?)
        if not cfg.Enabled then
            return
        end
        local payload = Presets.buildPulse(ctx.Config, presetName, overrides)
        if payload.enabled then
            pulseEvent:FireAllClients(payload)
        end
    end

    return {
        pulse = pulse,
        pulseAll = pulseAll,
        comboPitch = Presets.comboPitch,
        pingFn = pingFn,
    }
end

function ScreenJuice.Destroy(_ctx: any, api: any)
    if api.pingFn then
        api.pingFn.OnServerInvoke = nil
        api.pingFn = nil
    end
end

return ScreenJuice
