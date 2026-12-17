--!strict
-- Weather (server): rotates active weather modes and replicates changes to clients.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Cycle = require(ReplicatedStorage.Framework.Capability.Weather.Cycle)

local Weather = { Id = "Weather" }
local DEFINITION = { Folder = "Weather", Events = { "Changed" }, Functions = {} }
local ROTATION_SECONDS = 45

function Weather.Init(ctx: any): any
    local remotes = ctx.Remotes.server(DEFINITION)
    local changedEvent = remotes.Changed :: RemoteEvent
    local modes = Cycle.defaultModes()
    local modeIndex = 1
    local currentMode = modes[modeIndex]

    local function applyMode(mode: string): boolean
        local foundIndex = table.find(modes, mode)
        if not foundIndex then
            return false
        end
        modeIndex = foundIndex
        currentMode = mode
        changedEvent:FireAllClients(currentMode)
        return true
    end

    local connections: { RBXScriptConnection } = {
        Players.PlayerAdded:Connect(function(player: Player)
            changedEvent:FireClient(player, currentMode)
        end),
    }

    return {
        modes = modes,
        connections = connections,
        getIndex = function(): number
            return modeIndex
        end,
        set = applyMode,
        current = function(): string
            return currentMode
        end,
    }
end

function Weather.Start(_ctx: any, api: any)
    local elapsed = 0
    local conn = RunService.Heartbeat:Connect(function(dt: number)
        elapsed += dt
        if elapsed >= ROTATION_SECONDS then
            elapsed -= ROTATION_SECONDS
            local _idx, nextMode = Cycle.nextMode(api.modes, api.getIndex())
            api.set(nextMode)
        end
    end)
    table.insert(api.connections, conn)
end

function Weather.Destroy(_ctx: any, api: any)
    if type(api) ~= "table" or type(api.connections) ~= "table" then
        return
    end
    for _, conn in ipairs(api.connections) do
        conn:Disconnect()
    end
    api.connections = {}
end

return Weather
