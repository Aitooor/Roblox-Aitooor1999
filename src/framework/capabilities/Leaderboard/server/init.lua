--!strict
-- Leaderboard (server): publishes a score to an OrderedDataStore and answers the top N.
-- The ranking rules are pure; this only reads and writes, caches the page so a HUD
-- refreshing it does not spend quota, and never throws into the game.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Board = require(ReplicatedStorage.Framework.Capability.Leaderboard.Board)
local Push = require(script.Push)
local Store = require(script.Store)

local Leaderboard = { Id = "Leaderboard" }
local DEFINITION = { Folder = "Leaderboard", Events = { "State" }, Functions = {} }

local DEFAULT_CACHE_SECONDS = 15

function Leaderboard.Init(ctx: any): any
    local persistence = ctx.get("Persistence")
    local economy = ctx.get("Economy")

    local settings: any = {}
    if type(ctx.Config) == "table" and type(ctx.Config.Leaderboard) == "table" then
        settings = ctx.Config.Leaderboard
    end
    local publishSeconds = tonumber(settings.PublishSeconds) or 60
    local remotes = ctx.Remotes.server(DEFINITION)
    local topCount = math.max(1, math.floor(tonumber(settings.TopCount) or 10))
    local cacheSeconds = tonumber(settings.CacheSeconds) or DEFAULT_CACHE_SECONDS

    local store = Store.new({
        storeName = settings.Store,
        cacheSeconds = cacheSeconds,
        log = ctx.Logger,
    })

    -- The score's source is data: the coin balance by default, or a named counter.
    local counter = if type(settings.Counter) == "string" then settings.Counter else nil
    local function scoreOf(player: Player): number
        if counter then
            return persistence.get(player).stats[counter] or 0
        end
        return economy.get(player)
    end

    local api: any = {
        refreshSeconds = publishSeconds,
        score = scoreOf,
        top = function(count: number?): { Board.Entry }
            return Board.top(store.page(), math.clamp(count or topCount, 1, Store.PAGE))
        end,
        -- nil when the player is not inside the page we hold, instead of a wrong place.
        place = function(player: Player): number?
            return Board.place(store.page(), scoreOf(player), Store.PAGE)
        end,
        publish = function(player: Player): number
            return store.publish(player, scoreOf(player))
        end,
    }

    -- The screen is a read: it shows the board this server read, and the client counts nothing.
    api.push = Push.new(remotes.State :: RemoteEvent, api.top, api.place)

    persistence.loaded:connect(function(player: Player)
        api.push(player)
    end)

    return api
end

function Leaderboard.Start(_ctx: any, api: any)
    task.spawn(function()
        while true do
            for _, player in ipairs(Players:GetPlayers()) do
                api.publish(player)
                api.push(player)
            end
            task.wait(api.refreshSeconds)
        end
    end)
end

return Leaderboard
