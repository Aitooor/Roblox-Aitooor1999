--!strict
-- Quests (server): tracks configured quest progress from Progress counters and
-- validates reward claims via Remotes.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Board = require(ReplicatedStorage.Framework.Capability.Quests.Board)
local Signal = require(ReplicatedStorage.Framework.Core.Signal)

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

    local sent: { [Player]: string } = {}
    local watched: { [Player]: { any } } = {}

    local function buildPayload(player: Player): (string, { [string]: any })
        local counts: { [string]: number } = {}
        local claimedMap: { [string]: boolean } = {}
        for _, quest in ipairs(quests) do
            if counts[quest.Counter] == nil then
                counts[quest.Counter] = progress.get(player, quest.Counter)
            end
            if persistence.hasReward(player, Board.rewardKey(quest)) then
                claimedMap[quest.Id] = true
            end
        end

        local rows = Board.snapshot(quests, counts, claimedMap)
        local parts: { string } = {}
        for _, row in ipairs(rows) do
            table.insert(parts, `{row.Id}={row.Progress}/{row.Target}:{tostring(row.Claimed)}`)
        end
        return table.concat(parts, ","), { Quests = rows }
    end

    local function push(player: Player)
        local signature, payload = buildPayload(player)
        if sent[player] == signature then
            return
        end
        sent[player] = signature
        stateEvent:FireClient(player, payload)
    end

    persistence.loaded:connect(function(player: Player)
        push(player)
        watched[player] = {
            progress.changed:connect(function(changedPlayer: Player)
                if changedPlayer == player then
                    push(player)
                end
            end),
        }
    end)

    Players.PlayerRemoving:Connect(function(player: Player)
        sent[player] = nil
        local connections = watched[player]
        if connections then
            for _, connection in ipairs(connections) do
                connection:Disconnect()
            end
            watched[player] = nil
        end
    end)

    local function claim(player: Player, id: string): (boolean, string?)
        local quest = Board.find(quests, id)
        if not quest then
            return false, "unknown quest"
        end

        local count = progress.get(player, quest.Counter)
        local alreadyClaimed = persistence.hasReward(player, Board.rewardKey(quest))
        local ok, reason = Board.canClaim(quest, count, alreadyClaimed)
        if not ok then
            return false, reason
        end

        -- Mark the reward first so a second claim can never grant coins twice.
        persistence.markReward(player, Board.rewardKey(quest))
        if quest.RewardCoins > 0 then
            economy.add(player, quest.RewardCoins, `quest_{quest.Id}`)
        end
        claimed:fire(player, quest.Id, quest.RewardCoins)
        push(player)
        return true, nil
    end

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
        push = push,
    }
end

return Quests
