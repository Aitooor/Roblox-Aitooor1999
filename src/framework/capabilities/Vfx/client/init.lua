--!strict
-- Vfx (client): plays subtle camera shake via RenderStepped offset or expanding
-- neon particle bursts in Workspace, and cleans up all active effects in Destroy.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Presets = require(ReplicatedStorage.Framework.Capability.Vfx.Presets)
local Burst = require(script.Burst)
local Shake = require(script.Shake)

local Vfx = { Id = "Vfx" }
local DEFINITION = { Folder = "Vfx", Events = { "Play" }, Functions = {} }

function Vfx.Init(ctx: any): any
    local presets = Presets.normalise(ctx.Config)
    local remotes = ctx.Remotes.client(DEFINITION)
    local playEvent = remotes.Play :: RemoteEvent

    local burst = Burst.new()
    local shake = Shake.new()
    local connections: { RBXScriptConnection } = {}
    local running = true

    local function play(effectName: any, position: Vector3?)
        if not running or type(effectName) ~= "string" then
            return
        end
        local spec = presets[effectName]
        if not spec then
            return
        end
        if spec.Intensity > 0 then
            shake.add(spec.Duration, spec.Intensity)
        end
        if spec.Kind == "Burst" then
            burst.spawn(spec, position)
        end
    end

    table.insert(
        connections,
        playEvent.OnClientEvent:Connect(function(effectName: any, position: any)
            play(effectName, if typeof(position) == "Vector3" then position else nil)
        end)
    )

    table.insert(
        connections,
        RunService.RenderStepped:Connect(function()
            if running then
                shake.step()
            end
        end)
    )

    return {
        play = play,
        destroy = function()
            running = false
            shake.clear()
            for _, conn in ipairs(connections) do
                conn:Disconnect()
            end
            connections = {}
            burst.destroy()
        end,
    }
end

function Vfx.Destroy(_ctx: any, api: any)
    if api and type(api.destroy) == "function" then
        api.destroy()
    end
end

return Vfx
