--!strict
-- DayEvents (server): rotates scheduled server events and replicates State to clients.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Schedule = require(ReplicatedStorage.Framework.Capability.DayEvents.Schedule)

local DayEvents = { Id = "DayEvents" }
local DEFINITION = { Folder = "DayEvents", Events = { "State" }, Functions = {} }

function DayEvents.Init(ctx: any): any
    local events = Schedule.resolve(ctx.Config)
    local remotes = ctx.Remotes.server(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent

    local current: Schedule.EventSpec? = nil

    return {
        events = events,
        stateEvent = stateEvent,
        current = current,
        elapsed = 0,
        connections = {} :: { RBXScriptConnection },
        running = false,
        getCurrent = function(): Schedule.EventSpec?
            return current
        end,
        _setCurrent = function(ev: Schedule.EventSpec?)
            current = ev
        end,
    }
end

function DayEvents.Start(_ctx: any, api: any)
    api.running = true
    local initial = Schedule.currentEvent(api.events, api.elapsed)
    api.current = initial
    api._setCurrent(initial)

    local stateEvent: RemoteEvent = api.stateEvent

    table.insert(
        api.connections,
        Players.PlayerAdded:Connect(function(player: Player)
            if api.current then
                stateEvent:FireClient(player, api.current)
            end
        end)
    )

    if initial then
        for _, player in ipairs(Players:GetPlayers()) do
            stateEvent:FireClient(player, initial)
        end
    end

    task.spawn(function()
        while api.running do
            local dt = task.wait(1)
            if not api.running then
                break
            end
            api.elapsed += dt
            local nextEv = Schedule.currentEvent(api.events, api.elapsed)
            local prevId = if api.current then api.current.Id else nil
            local nextId = if nextEv then nextEv.Id else nil
            if nextEv and nextId ~= prevId then
                api.current = nextEv
                api._setCurrent(nextEv)
                stateEvent:FireAllClients(nextEv)
            end
        end
    end)
end

function DayEvents.Destroy(_ctx: any, api: any)
    api.running = false
    for _, conn in ipairs(api.connections) do
        conn:Disconnect()
    end
    api.connections = {}
end

return DayEvents
