--!strict
-- Matchmaking (server): Elo/MMR rating persistence via Progress and N-team player balancing.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Rating = require(ReplicatedStorage.Framework.Capability.Matchmaking.Rating)

local Matchmaking = { Id = "Matchmaking" }
local RATING_COUNTER = "Rating"

local function positiveNumber(value: any, fallback: number): number
    if type(value) == "number" and value == value and value > 0 then
        return value
    end
    return fallback
end

function Matchmaking.Init(ctx: any): any
    local progress = ctx.get("Progress")
    local cfg = if type(ctx.Config) == "table" and type(ctx.Config.Matchmaking) == "table"
        then ctx.Config.Matchmaking
        else {}
    local defaultRating = positiveNumber(cfg.DefaultRating, Rating.DEFAULT_RATING)
    local kFactor = if type(cfg.KFactor) == "number"
            and cfg.KFactor == cfg.KFactor
            and cfg.KFactor >= 0
        then cfg.KFactor
        else Rating.DEFAULT_K_FACTOR

    local function getRating(player: Player): number
        local stored = progress.get(player, RATING_COUNTER)
        if stored <= 0 then
            return defaultRating
        end
        return stored
    end

    local function recordMatch(winner: Player, loser: Player): (number, number)
        local winnerRating = getRating(winner)
        local loserRating = getRating(loser)
        local nextWinner, nextLoser = Rating.updateElo(winnerRating, loserRating, 1, kFactor)
        nextWinner = math.max(1, nextWinner)
        nextLoser = math.max(1, nextLoser)
        progress.set(winner, RATING_COUNTER, nextWinner)
        progress.set(loser, RATING_COUNTER, nextLoser)
        return nextWinner, nextLoser
    end

    local function balance(players: { Player }, teamCount: number?): { { Player } }
        local entries: { Rating.Entry } = {}
        local byId: { [string]: Player } = {}
        for _, player in ipairs(players) do
            local key = tostring(player.UserId)
            byId[key] = player
            table.insert(entries, {
                Id = key,
                Rating = getRating(player),
            })
        end

        local balanced = Rating.balanceTeams(entries, teamCount)
        local teams: { { Player } } = {}
        for index, team in ipairs(balanced) do
            local list: { Player } = {}
            for _, entry in ipairs(team) do
                local player = byId[entry.Id]
                if player then
                    table.insert(list, player)
                end
            end
            teams[index] = list
        end
        return teams
    end

    return {
        getRating = getRating,
        recordMatch = recordMatch,
        balance = balance,
    }
end

return Matchmaking
