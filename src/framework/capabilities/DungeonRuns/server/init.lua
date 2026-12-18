--!strict
-- DungeonRuns (server): manages difficulty entry, active runs, clears, and scaled rewards.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Signal = require(ReplicatedStorage.Framework.Core.Signal)
local Stages = require(ReplicatedStorage.Framework.Capability.DungeonRuns.Stages)

type PlayerRuns = { Cleared: { [string]: boolean }, Best: { [string]: number }, Active: string? }

local DungeonRuns = { Id = "DungeonRuns" }
local DEFINITION = { Folder = "DungeonRuns", Events = { "State", "Completed" }, Functions = { "Enter" } }

function DungeonRuns.Init(ctx: any): any
    local economy = ctx.get("Economy")
    local config = Stages.normalise(ctx.Config)
    local remotes = ctx.Remotes.server(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local completedEvent = remotes.Completed :: RemoteEvent
    local enterFn = remotes.Enter :: RemoteFunction

    local runsByPlayer: { [Player]: PlayerRuns } = {}
    local enteredSignal = Signal.new()
    local completedSignal = Signal.new()

    local function stateOf(player: Player): PlayerRuns
        local entry = runsByPlayer[player] or { Cleared = {}, Best = {}, Active = nil }
        runsByPlayer[player] = entry
        return entry
    end

    local function push(player: Player)
        local s = stateOf(player)
        stateEvent:FireClient(player, Stages.snapshot(config, s.Cleared, s.Best, s.Active, economy.get(player)))
    end

    local function enterRun(player: Player, stageId: any): (boolean, string?)
        local stage = if type(stageId) == "string" then Stages.find(config, stageId) else nil
        if not stage then
            return false, "Unknown stage"
        end
        local s = stateOf(player)
        local ok, reason = Stages.canEnter(stage, s.Cleared, economy.get(player))
        if not ok then
            return false, reason
        end
        if stage.EntryCost > 0 then
            economy.add(player, -stage.EntryCost, "dungeon_entry")
        end
        s.Active = stage.Id
        enteredSignal:fire(player, stage)
        push(player)
        return true, nil
    end

    local function completeRun(player: Player, stageId: string?, elapsedSeconds: number): Stages.ClearResult?
        local s = stateOf(player)
        local targetId = stageId or s.Active
        local stage = if targetId then Stages.find(config, targetId) else nil
        if not stage then
            return nil
        end
        local result = Stages.recordClear(s.Cleared, s.Best, stage.Id, elapsedSeconds)
        local scaled = Stages.scaleStats(stage, config.BaseHp, config.BaseReward)
        if scaled.Reward > 0 then
            economy.add(player, scaled.Reward, "dungeon_clear")
        end
        if s.Active == stage.Id then
            s.Active = nil
        end
        completedEvent:FireClient(player, stage.Id, scaled.Reward, result.BestTime, result.IsNewBest)
        completedSignal:fire(player, stage.Id, scaled.Reward, result.BestTime, result.IsNewBest)
        push(player)
        return result
    end

    enterFn.OnServerInvoke = enterRun
    Players.PlayerAdded:Connect(push)
    Players.PlayerRemoving:Connect(function(player: Player)
        runsByPlayer[player] = nil
    end)
    economy.changed:connect(function(player: Player)
        if player.Parent then
            push(player)
        end
    end)

    return {
        completeRun = completeRun,
        getActive = function(p: Player): string?
            return stateOf(p).Active
        end,
        entered = enteredSignal,
        completed = completedSignal,
    }
end

return DungeonRuns
