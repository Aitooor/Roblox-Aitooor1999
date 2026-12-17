--!strict
-- Lobby (server): manages ready-up queue, countdown, and matchStarted Signal.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Queue = require(ReplicatedStorage.Framework.Capability.Lobby.Queue)
local Signal = require(ReplicatedStorage.Framework.Core.Signal)

local Lobby = { Id = "Lobby" }
local DEFINITION = { Folder = "Lobby", Events = { "State", "Ready" }, Functions = {} }

export type Phase = "Waiting" | "Countdown" | "InMatch"

local TICK_SECONDS = 0.25

function Lobby.Init(ctx: any): any
    local config = Queue.resolve(ctx.Config)
    local remotes = ctx.Remotes.server(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local readyEvent = remotes.Ready :: RemoteEvent

    local queue = Queue.new()
    local matchStarted = Signal.new()
    local phase: Phase = "Waiting"
    local countdownRemaining = 0
    local connections: { RBXScriptConnection } = {}

    local function payloadFor(player: Player): { [string]: any }
        local total, readyCount = Queue.counts(queue)
        return {
            phase = phase,
            playerCount = total,
            readyCount = readyCount,
            minPlayers = config.MinPlayers,
            maxPlayers = config.MaxPlayers,
            countdown = math.max(0, math.ceil(countdownRemaining)),
            ready = queue.players[player.UserId] == true,
        }
    end

    local function broadcastState()
        for _, player in ipairs(Players:GetPlayers()) do
            stateEvent:FireClient(player, payloadFor(player))
        end
    end

    local function startMatch()
        phase = "InMatch"
        countdownRemaining = 0
        broadcastState()
        matchStarted:fire(table.clone(queue.order))
    end

    local function evaluateQueue()
        if phase == "InMatch" then
            return
        end
        if Queue.canStart(queue, config) then
            if phase == "Waiting" then
                if config.CountdownSeconds <= 0 then
                    startMatch()
                    return
                end
                phase = "Countdown"
                countdownRemaining = config.CountdownSeconds
            end
        elseif phase == "Countdown" then
            phase = "Waiting"
            countdownRemaining = 0
        end
        broadcastState()
    end

    for _, player in ipairs(Players:GetPlayers()) do
        Queue.addPlayer(queue, player.UserId, config.MaxPlayers)
    end

    table.insert(
        connections,
        Players.PlayerAdded:Connect(function(player: Player)
            if phase ~= "InMatch" then
                Queue.addPlayer(queue, player.UserId, config.MaxPlayers)
            end
            broadcastState()
        end)
    )

    table.insert(
        connections,
        Players.PlayerRemoving:Connect(function(player: Player)
            Queue.removePlayer(queue, player.UserId)
            evaluateQueue()
        end)
    )

    table.insert(
        connections,
        readyEvent.OnServerEvent:Connect(function(player: Player, readyArg: any)
            if phase == "InMatch" then
                return
            end
            if queue.players[player.UserId] == nil then
                if not Queue.addPlayer(queue, player.UserId, config.MaxPlayers) then
                    return
                end
            end
            local nextReady = if type(readyArg) == "boolean"
                then readyArg
                else not (queue.players[player.UserId] == true)
            Queue.setReady(queue, player.UserId, nextReady)
            evaluateQueue()
        end)
    )

    return {
        matchStarted = matchStarted,
        running = true,
        connections = connections,
        getPhase = function(): Phase
            return phase
        end,
        resetLobby = function()
            phase = "Waiting"
            countdownRemaining = 0
            for _, player in ipairs(Players:GetPlayers()) do
                if queue.players[player.UserId] == nil then
                    Queue.addPlayer(queue, player.UserId, config.MaxPlayers)
                else
                    Queue.setReady(queue, player.UserId, false)
                end
            end
            broadcastState()
        end,
        tick = function(dt: number)
            if phase ~= "Countdown" then
                return
            end
            countdownRemaining -= dt
            if countdownRemaining <= 0 then
                startMatch()
            else
                broadcastState()
            end
        end,
    }
end

function Lobby.Start(_ctx: any, api: any)
    task.spawn(function()
        while api.running do
            task.wait(TICK_SECONDS)
            if api.running then
                api.tick(TICK_SECONDS)
            end
        end
    end)
end

function Lobby.Destroy(_ctx: any, api: any)
    api.running = false
    for _, conn in ipairs(api.connections) do
        conn:Disconnect()
    end
    api.connections = {}
end

return Lobby
