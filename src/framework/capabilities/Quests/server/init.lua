--!strict
-- Quests (server): tracks configured quest progress from Progress counters and
-- validates reward claims via Remotes.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Board = require(ReplicatedStorage.Framework.Capability.Quests.Board)
local Signal = require(ReplicatedStorage.Framework.Core.Signal)
local StateSync = require(script.StateSync)
local ClaimService = require(script.ClaimService)

local Quests = { Id = "Quests" }
local DEFINITION = { Folder = "Quests", Events = { "State" }, Functions = { "Claim" } }

function Quests.Init(ctx: any): any
    local persistence = ctx.get("Persistence")
    local economy = ctx.get("Economy")
    local progress = ctx.get("Progress")
    local quests = Board.normalise(ctx.Config)
    local claimed = Signal.new()

    local remotes = ctx.Remotes.server(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local claimFunction = remotes.Claim :: RemoteFunction

    local stateSync = StateSync.new({
        quests = quests,
        progress = progress,
        persistence = persistence,
        stateEvent = stateEvent,
    })

    local claim = ClaimService.new({
        quests = quests,
        progress = progress,
        persistence = persistence,
        economy = economy,
        claimed = claimed,
        push = stateSync.push,
    })

    persistence.loaded:connect(function(player: Player)
        stateSync.attach(player)
    end)

    Players.PlayerRemoving:Connect(function(player: Player)
        stateSync.detach(player)
    end)

    claimFunction.OnServerInvoke = function(player: Player, id: any): (boolean, string?)
        if type(id) ~= "string" then
            return false, "unknown quest"
        end
        return claim(player, id)
    end

    return {
        quests = quests,
        claimed = claimed,
        claim = claim,
        push = stateSync.push,
    }
end

return Quests
