--!strict
-- Leaderboard (server): publishes a score to an OrderedDataStore and answers the top N.
-- The ranking rules are pure; this only reads and writes, and never throws into the
-- game when the store is unhappy.

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Board = require(ReplicatedStorage.Framework.Capabilities.Leaderboard.Board)

local Leaderboard = { Id = "Leaderboard" }

local DEFAULT_STORE = "FrameworkBoard_v1"
local PAGE = 100

function Leaderboard.Init(ctx: any): any
    local persistence = ctx.get("Persistence")
    local economy = ctx.get("Economy")
    local log = ctx.Logger

    local settings: any = {}
    if type(ctx.Config) == "table" and type(ctx.Config.Leaderboard) == "table" then
        settings = ctx.Config.Leaderboard
    end
    local publishSeconds = tonumber(settings.PublishSeconds) or 60
    local topCount = tonumber(settings.TopCount) or 10

    local ok, store = pcall(function()
        return DataStoreService:GetOrderedDataStore(settings.Store or DEFAULT_STORE)
    end)
    if not ok then
        log:error(`Leaderboard: no store, the board will stay empty ({store})`)
        store = nil
    end

    -- The score's source is data: the coin balance by default, or a named counter.
    local counter = if type(settings.Counter) == "string" then settings.Counter else nil
    local function scoreOf(player: Player): number
        if counter then
            return persistence.get(player).stats[counter] or 0
        end
        return economy.get(player)
    end

    local function read(count: number): { Board.Entry }
        if not store then
            return {}
        end
        local okPage, pages = pcall(function()
            return store:GetSortedAsync(false, math.clamp(count, 1, PAGE))
        end)
        if not okPage then
            log:error(`Leaderboard: could not read the board ({pages})`)
            return {}
        end

        local entries: { Board.Entry } = {}
        for _, entry in ipairs((pages :: DataStorePages):GetCurrentPage()) do
            entries[#entries + 1] = { UserId = tostring(entry.key), Score = entry.value }
        end
        return Board.top(entries, count)
    end

    return {
        refreshSeconds = publishSeconds,
        score = scoreOf,
        top = function(count: number?): { Board.Entry }
            return read(count or topCount)
        end,
        publish = function(player: Player): number
            local score = scoreOf(player)
            if store then
                pcall(function()
                    store:SetAsync(tostring(player.UserId), score)
                end)
            end
            return score
        end,
        -- The real board is bigger than one page, so a place is "inside the top PAGE,
        -- or beyond it"; a page is what the API gives in one read.
        place = function(player: Player): number
            return Board.place(read(PAGE), scoreOf(player))
        end,
    }
end

function Leaderboard.Start(_ctx: any, api: any)
    task.spawn(function()
        while true do
            for _, player in ipairs(Players:GetPlayers()) do
                api.publish(player)
            end
            task.wait(api.refreshSeconds)
        end
    end)
end

return Leaderboard
