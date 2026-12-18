--!strict
-- CollectionBook (server): tracks discoveries per player and grants milestone coins.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Index = require(ReplicatedStorage.Framework.Capability.CollectionBook.Index)
local Signal = require(ReplicatedStorage.Framework.Core.Signal)
local Claim = require(script.Claim)

local CollectionBook = { Id = "CollectionBook" }
local DEFINITION = { Folder = "CollectionBook", Events = { "State", "Discovered" }, Functions = { "Claim" } }

function CollectionBook.Init(ctx: any): any
    local economy = ctx.get("Economy")
    local config = Index.normalise(ctx.Config)
    local discoveredSignal = Signal.new()
    local found: { [Player]: { [string]: boolean } } = {}
    local claimed: { [Player]: { [string]: boolean } } = {}

    local remotes = ctx.Remotes.server(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local discoveredEvent = remotes.Discovered :: RemoteEvent
    local claimFunction = remotes.Claim :: RemoteFunction

    local function maps(player: Player): ({ [string]: boolean }, { [string]: boolean })
        found[player] = found[player] or {}
        claimed[player] = claimed[player] or {}
        return found[player], claimed[player]
    end

    local function push(player: Player)
        local f, c = maps(player)
        stateEvent:FireClient(player, Index.snapshot(config, f, c))
    end

    local function discover(player: Player, entryId: string): boolean
        local f = maps(player)
        local isKnown = false
        for _, entry in ipairs(config.Entries) do
            isKnown = isKnown or entry.Id == entryId
        end
        if not isKnown or not Index.discover(f, entryId) then
            return false
        end
        discoveredSignal:fire(player, entryId)
        discoveredEvent:FireClient(player, entryId)
        push(player)
        return true
    end

    local claim = Claim.new(config, economy, maps, push)
    claimFunction.OnServerInvoke = function(player: Player, id: any): (boolean, string?)
        if type(id) ~= "string" then
            return false, "unknown milestone"
        end
        return claim(player, id)
    end

    Players.PlayerAdded:Connect(push)
    Players.PlayerRemoving:Connect(function(player: Player)
        found[player], claimed[player] = nil, nil
    end)

    return {
        discover = discover,
        discovered = discoveredSignal,
        getCompletion = function(player: Player)
            return Index.completion(config, (maps(player)))
        end,
        claim = claim,
        push = push,
    }
end

return CollectionBook
