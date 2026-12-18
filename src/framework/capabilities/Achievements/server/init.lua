--!strict
-- Achievements (server): watches Progress in Start, awards Roblox badges and
-- optional coin rewards via Economy, persists unlocks via Persistence.markReward.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Catalog = require(ReplicatedStorage.Framework.Capability.Achievements.Catalog)
local Signal = require(ReplicatedStorage.Framework.Core.Signal)
local Evaluator = require(script.Evaluator)
local StatePublisher = require(script.StatePublisher)

local Achievements = { Id = "Achievements" }
local DEFINITION = { Folder = "Achievements", Events = { "State", "Unlocked" }, Functions = {} }

function Achievements.Init(ctx: any): any
    local persistence = ctx.get("Persistence")
    local progress = ctx.get("Progress")
    local rules = Catalog.normalise(ctx.Config)
    local unlockedSignal = Signal.new()

    local remotes = ctx.Remotes.server(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local unlockedEvent = remotes.Unlocked :: RemoteEvent

    local publisher = StatePublisher.new({
        rules = rules,
        persistence = persistence,
        progress = progress,
        stateEvent = stateEvent,
    })

    local evaluator = Evaluator.new({
        rules = rules,
        persistence = persistence,
        progress = progress,
        unlockedSignal = unlockedSignal,
        unlockedEvent = unlockedEvent,
        push = publisher.push,
    })

    Players.PlayerRemoving:Connect(function(player: Player)
        publisher.clear(player)
    end)

    return {
        rules = rules,
        unlocked = unlockedSignal,
        evaluate = evaluator.evaluate,
        push = publisher.push,
        setEconomy = evaluator.setEconomy,
        persistence = persistence,
        progress = progress,
    }
end

function Achievements.Start(ctx: any, api: any)
    local economy = ctx.get("Economy")
    if economy then
        api.setEconomy(economy)
    end

    api.persistence.loaded:connect(function(player: Player)
        api.evaluate(player)
    end)

    api.progress.changed:connect(function(player: Player)
        api.evaluate(player)
    end)

    for _, player in ipairs(Players:GetPlayers()) do
        api.evaluate(player)
    end
end

return Achievements
