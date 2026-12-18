--!strict
-- Abilities (server): validates Cast remote cooldowns and applies Dash, Shockwave, and Heal.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Cooldown = require(ReplicatedStorage.Framework.Capability.Abilities.Cooldown)
local Effects = require(script.Effects)

local Abilities = { Id = "Abilities" }
local DEFINITION = { Folder = "Abilities", Events = { "Cast", "State" }, Functions = {} }

function Abilities.Init(ctx: any): any
    local remotes = ctx.Remotes.server(DEFINITION)
    local castEvent = remotes.Cast :: RemoteEvent
    local stateEvent = remotes.State :: RemoteEvent

    local trackers: { [Player]: Cooldown.Tracker } = {}
    local connections: { RBXScriptConnection } = {}

    local api = {
        enemies = nil :: any,
        trackers = trackers,
        connections = connections,
        castEvent = castEvent,
        stateEvent = stateEvent,
    }

    local function trackerFor(player: Player): Cooldown.Tracker
        local tracker = trackers[player]
        if not tracker then
            tracker = Cooldown.new()
            trackers[player] = tracker
        end
        return tracker
    end

    table.insert(
        connections,
        Players.PlayerRemoving:Connect(function(player: Player)
            trackers[player] = nil
        end)
    )

    table.insert(
        connections,
        castEvent.OnServerEvent:Connect(function(player: Player, abilityId: any)
            if not Cooldown.isValid(abilityId) then
                return
            end
            local id = abilityId :: Cooldown.AbilityId
            local now = os.clock()
            local tracker = trackerFor(player)
            if not Cooldown.canCast(tracker, id, now) then
                return
            end

            if Effects.execute(id, player, api.enemies) then
                Cooldown.recordCast(tracker, id, now)
                stateEvent:FireClient(player, {
                    id = id,
                    cooldown = Cooldown.duration(id),
                })
            end
        end)
    )

    return api
end

function Abilities.Start(ctx: any, api: any)
    api.enemies = ctx.get("Enemies")
end

function Abilities.Destroy(_ctx: any, api: any)
    for _, conn in ipairs(api.connections) do
        conn:Disconnect()
    end
    api.connections = {}
    table.clear(api.trackers)
end

return Abilities
