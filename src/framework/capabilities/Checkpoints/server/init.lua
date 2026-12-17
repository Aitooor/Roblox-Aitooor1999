--!strict
-- Checkpoints (server): tracks per-player gate progression, awards Laps in Progress,
-- and replicates State to clients.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Course = require(ReplicatedStorage.Framework.Capability.Checkpoints.Course)
local GateBuilder = require(script.GateBuilder)

local Checkpoints = { Id = "Checkpoints" }
local DEFINITION = { Folder = "Checkpoints", Events = { "State" }, Functions = {} }

type PlayerProgress = { current: number, laps: number }

function Checkpoints.Init(ctx: any): any
    local progress = ctx.get("Progress")
    local stateEvent = ctx.Remotes.server(DEFINITION).State :: RemoteEvent
    local gates = Course.normalise(ctx.Config)
    local total = #gates
    local byPlayer: { [Player]: PlayerProgress } = {}
    local debounce: { [Player]: boolean } = {}
    local connections: { RBXScriptConnection } = {}

    local function stateFor(player: Player): PlayerProgress
        local entry = byPlayer[player] or { current = 0, laps = 0 }
        byPlayer[player] = entry
        return entry
    end

    local function pushState(player: Player)
        local entry = stateFor(player)
        stateEvent:FireClient(player, {
            current = entry.current,
            total = total,
            laps = entry.laps,
            ratio = Course.progressRatio(entry.current, total),
        })
    end

    GateBuilder.spawn(gates, function(player: Player, gateIndex: number)
        local entry = stateFor(player)
        if debounce[player] or gateIndex ~= entry.current + 1 then
            return
        end
        debounce[player] = true
        local nextGate, nextLaps, completed = Course.advance(entry.current, total, entry.laps)
        entry.current, entry.laps = nextGate, nextLaps
        if completed then
            progress.add(player, "Laps", 1)
        end
        pushState(player)
        task.delay(0.35, function()
            debounce[player] = nil
        end)
    end)

    table.insert(connections, Players.PlayerAdded:Connect(pushState))
    table.insert(
        connections,
        Players.PlayerRemoving:Connect(function(player: Player)
            byPlayer[player] = nil
            debounce[player] = nil
        end)
    )
    for _, player in ipairs(Players:GetPlayers()) do
        pushState(player)
    end

    return { gates = gates, connections = connections, byPlayer = byPlayer, debounce = debounce }
end

function Checkpoints.Destroy(_ctx: any, api: any)
    GateBuilder.destroyAll()
    for _, conn in ipairs(api.connections) do
        conn:Disconnect()
    end
    api.connections = {}
    table.clear(api.byPlayer)
    table.clear(api.debounce)
end

return Checkpoints
