--!strict
-- Combat (server): validates swing cooldowns, damages Enemies or PvP players in arc, applies knockback, fires Hit.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Hitbox = require(ReplicatedStorage.Framework.Capability.Combat.Hitbox)
local SwingProcessor = require(script.SwingProcessor)

local Combat = { Id = "Combat" }
local DEFINITION = { Folder = "Combat", Events = { "Swing", "Hit" }, Functions = {} }

function Combat.Init(ctx: any): any
    local config = Hitbox.resolve(ctx.Config)
    local remotes = ctx.Remotes.server(DEFINITION)
    local swingEvent = remotes.Swing :: RemoteEvent
    local hitEvent = remotes.Hit :: RemoteEvent

    local lastSwing: { [Player]: number } = {}
    local connections: { RBXScriptConnection } = {}

    local api = {
        enemies = nil :: any,
        config = config,
        lastSwing = lastSwing,
        connections = connections,
        swingEvent = swingEvent,
        hitEvent = hitEvent,
    }

    table.insert(
        connections,
        Players.PlayerRemoving:Connect(function(player: Player)
            lastSwing[player] = nil
        end)
    )

    table.insert(
        connections,
        swingEvent.OnServerEvent:Connect(function(player: Player)
            SwingProcessor.processSwing(player, api)
        end)
    )

    return api
end

function Combat.Start(ctx: any, api: any)
    api.enemies = ctx.get("Enemies")
end

function Combat.Destroy(_ctx: any, api: any)
    for _, conn in ipairs(api.connections) do
        conn:Disconnect()
    end
    api.connections = {}
    table.clear(api.lastSwing)
end

return Combat
