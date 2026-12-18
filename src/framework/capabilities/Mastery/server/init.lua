--!strict
-- Mastery (server): per-player skill/weapon mastery progression with milestone rewards.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Signal = require(ReplicatedStorage.Framework.Core.Signal)
local State = require(script.State)

local Mastery = { Id = "Mastery" }
local DEFINITION = { Folder = "Mastery", Events = { "State", "LeveledUp" }, Functions = { "Action" } }

function Mastery.Init(ctx: any): any
    local cfg = if type(ctx.Config) == "table" and type(ctx.Config.Mastery) == "table" then ctx.Config.Mastery else {}
    local remotes = ctx.Remotes.server(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local leveledUpEvent = remotes.LeveledUp :: RemoteEvent
    local actionFunction = remotes.Action :: RemoteFunction
    local leveledUpSignal = Signal.new()

    local state = State.new({
        tracks = cfg.Tracks,
        stateEvent = stateEvent,
        leveledUpEvent = leveledUpEvent,
        leveledUpSignal = leveledUpSignal,
    })

    actionFunction.OnServerInvoke = function(player: Player, action: any): (boolean, any)
        if action == "Refresh" then
            state.push(player)
            return true, nil
        end
        return false, "Unknown action"
    end

    local removingConn = Players.PlayerRemoving:Connect(function(player: Player)
        state.clear(player)
    end)

    return {
        registerTrack = state.registerTrack,
        addXp = state.addXp,
        getProgress = state.getProgress,
        getLevel = state.getLevel,
        push = state.push,
        setPersistence = state.setPersistence,
        leveledUp = leveledUpSignal,
        connections = { removingConn } :: { any },
    }
end

function Mastery.Start(ctx: any, api: any)
    local persistence = ctx.get("Persistence")
    if persistence then
        api.setPersistence(persistence)
        if persistence.loaded then
            table.insert(
                api.connections,
                persistence.loaded:connect(function(player: Player)
                    api.push(player)
                end)
            )
        end
    end

    for _, player in ipairs(Players:GetPlayers()) do
        api.push(player)
    end
end

function Mastery.Destroy(_ctx: any, api: any)
    for _, conn in ipairs(api.connections) do
        if type(conn.Disconnect) == "function" then
            conn:Disconnect()
        elseif type(conn.disconnect) == "function" then
            conn:disconnect()
        end
    end
    table.clear(api.connections)
end

return Mastery
