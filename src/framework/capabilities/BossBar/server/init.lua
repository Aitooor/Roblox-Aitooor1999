--!strict
-- BossBar (server): watches Enemies in Start for Boss enemies and pushes BossBar/State remote.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Spec = require(ReplicatedStorage.Framework.Capability.BossBar.Spec)

local BossBar = { Id = "BossBar" }
local DEFINITION = { Folder = "BossBar", Events = { "State" }, Functions = {} }

function BossBar.Init(ctx: any): any
    local spec = Spec.resolve(ctx.Config)
    local remotes = ctx.Remotes.server(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent

    local current: Spec.BossState = {
        active = false,
        name = "",
        hp = 0,
        maxHp = 0,
    }

    return {
        spec = spec,
        stateEvent = stateEvent,
        current = current,
        connections = {} :: { RBXScriptConnection },
        running = true,
    }
end

function BossBar.Start(ctx: any, api: any)
    local enemies = ctx.get("Enemies")
    local stateEvent: RemoteEvent = api.stateEvent
    local spec: Spec.Config = api.spec

    table.insert(
        api.connections,
        Players.PlayerAdded:Connect(function(player: Player)
            stateEvent:FireClient(player, api.current)
        end)
    )

    if not enemies or not enemies.getActiveEnemies then
        return
    end

    table.insert(
        api.connections,
        RunService.Heartbeat:Connect(function()
            if not api.running then
                return
            end
            local nextState = Spec.selectBoss(enemies.getActiveEnemies(), spec.Title)
            local prev: Spec.BossState = api.current
            if
                nextState.active ~= prev.active
                or nextState.hp ~= prev.hp
                or nextState.maxHp ~= prev.maxHp
                or nextState.name ~= prev.name
            then
                api.current = nextState
                stateEvent:FireAllClients(nextState)
            end
        end)
    )
end

function BossBar.Destroy(_ctx: any, api: any)
    api.running = false
    for _, conn in ipairs(api.connections) do
        conn:Disconnect()
    end
    api.connections = {}
end

return BossBar
