--!strict
-- LuckMeter (server): tracks personal luck sources and global server surges.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Luck = require(ReplicatedStorage.Framework.Capability.LuckMeter.Luck)
local Signal = require(ReplicatedStorage.Framework.Core.Signal)
local LuckService = require(script.LuckService)

local LuckMeter = { Id = "LuckMeter" }
local DEFINITION = { Folder = "LuckMeter", Events = { "State", "Surge" }, Functions = { "GetState" } }

function LuckMeter.Init(ctx: any): any
    local config = Luck.normalise(ctx.Config)
    local changed = Signal.new()
    local remotes = ctx.Remotes.server(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local surgeEvent = remotes.Surge :: RemoteEvent
    local getStateFn = remotes.GetState :: RemoteFunction

    local svc: LuckService.ServiceState = {
        config = config,
        states = {} :: { [Player]: Luck.LuckState },
        surge = nil,
        changed = changed,
        stateEvent = stateEvent,
        surgeEvent = surgeEvent,
    }

    getStateFn.OnServerInvoke = function(player: Player): Luck.Snapshot
        return LuckService.snapshotFor(svc, player)
    end

    return {
        svc = svc,
        changed = changed,
        running = false,
        connections = {} :: { RBXScriptConnection },
        getLuck = function(player: Player): number
            return LuckService.getLuck(svc, player)
        end,
        setSource = function(player: Player, key: string, bonus: number, duration: number?)
            LuckService.setSource(svc, player, key, bonus, duration)
        end,
        triggerSurge = function(multiplier: number, duration: number, label: string?)
            LuckService.triggerSurge(svc, multiplier, duration, label)
        end,
    }
end

function LuckMeter.Start(_ctx: any, api: any)
    local svc: LuckService.ServiceState = api.svc
    api.running = true

    table.insert(
        api.connections,
        Players.PlayerAdded:Connect(function(player: Player)
            LuckService.pushPlayer(svc, player)
        end)
    )
    table.insert(
        api.connections,
        Players.PlayerRemoving:Connect(function(player: Player)
            svc.states[player] = nil
        end)
    )

    for _, player in ipairs(Players:GetPlayers()) do
        LuckService.pushPlayer(svc, player)
    end

    task.spawn(function()
        while api.running do
            task.wait(1)
            if not api.running then
                break
            end
            LuckService.tickAll(svc)
        end
    end)
end

function LuckMeter.Destroy(_ctx: any, api: any)
    api.running = false
    for _, conn in ipairs(api.connections) do
        conn:Disconnect()
    end
    api.connections = {}
    api.svc.states = {}
end

return LuckMeter
