--!strict
-- Leaderboard (server): publishes a score to an OrderedDataStore and answers the top N.
-- The ranking rules are pure; this only reads and writes, caches the page so a HUD
-- refreshing it does not spend quota, and never throws into the game.

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Board = require(ReplicatedStorage.Framework.Capabilities.Leaderboard.Board)

local Leaderboard = { Id = "Leaderboard" }
local DEFINITION = { Folder = "Leaderboard", Events = { "State" }, Functions = {} }
local TOP_ROWS = 10

local DEFAULT_STORE = "FrameworkBoard_v1"
local PAGE = 100
local CACHE_SECONDS = 15

function Leaderboard.Init(ctx: any): any
    local persistence = ctx.get("Persistence")
    local economy = ctx.get("Economy")
    local log = ctx.Logger

    local settings: any = {}
    if type(ctx.Config) == "table" and type(ctx.Config.Leaderboard) == "table" then
        settings = ctx.Config.Leaderboard
    end
    local publishSeconds = tonumber(settings.PublishSeconds) or 60
    local remotes = ctx.Remotes.server(DEFINITION)
    local topCount = math.max(1, math.floor(tonumber(settings.TopCount) or 10))
    local cacheSeconds = tonumber(settings.CacheSeconds) or CACHE_SECONDS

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

    local cached: { entries: { Board.Entry }, at: number } = { entries = {}, at = 0 }

    -- One page, reused: reading it per call would spend the store's read quota for no
    -- new information.
    local function page(): { Board.Entry }
        local now = os.clock()
        if now - cached.at < cacheSeconds and #cached.entries > 0 then
            return cached.entries
        end
        if not store then
            return {}
        end

        local okPage, pages = pcall(function()
            return store:GetSortedAsync(false, PAGE)
        end)
        if not okPage then
            log:error(`Leaderboard: could not read the board ({pages})`)
            return cached.entries
        end

        local entries: { Board.Entry } = {}
        for _, entry in ipairs((pages :: DataStorePages):GetCurrentPage()) do
            entries[#entries + 1] = { UserId = tostring(entry.key), Score = entry.value, Place = 0 }
        end
        cached.entries = Board.top(entries, PAGE)
        cached.at = now
        return cached.entries
    end

    local published: { [Player]: number } = {}

    Players.PlayerRemoving:Connect(function(player: Player)
        published[player] = nil
    end)

    local api = {
        refreshSeconds = publishSeconds,
        score = scoreOf,
        top = function(count: number?): { Board.Entry }
            return Board.top(page(), math.clamp(count or topCount, 1, PAGE))
        end,
        -- nil when the player is not inside the page we hold, instead of a wrong place.
        place = function(player: Player): number?
            return Board.place(page(), scoreOf(player), PAGE)
        end,
        publish = function(player: Player): number
            local score = scoreOf(player)
            if published[player] == score then
                return score
            end
            if store then
                local okWrite, err = pcall(function()
                    store:SetAsync(tostring(player.UserId), score)
                end)
                if not okWrite then
                    log:error(`Leaderboard: could not publish {player.Name} ({err})`)
                    return score
                end
            end
            published[player] = score
            return score
        end,
    }

    -- The screen is a read: it shows the board this server read, and the client counts nothing.
    -- A name is not a number, so it is looked up once per player and cached — looking it up on
    -- every refresh would be a web call per row per minute.
    local stateEvent = remotes.State :: RemoteEvent
    local nameCache: { [string]: string } = {}

    local function nameOf(userId: string): string
        local remembered = nameCache[userId]
        if remembered then
            return remembered
        end
        local looked, name = pcall(function()
            return Players:GetNameFromUserIdAsync(tonumber(userId) or 0)
        end)
        local resolved = if looked and type(name) == "string" then name else "Player"
        nameCache[userId] = resolved
        return resolved
    end

    api.push = function(player: Player)
        local mine = tostring(player.UserId)
        local entries: { any } = {}
        local present = false
        for _, entry in ipairs(api.top(TOP_ROWS)) do
            local yours = entry.UserId == mine
            present = present or yours
            table.insert(entries, {
                Place = entry.Place,
                Score = entry.Score,
                Name = if yours then player.Name else nameOf(entry.UserId),
                You = yours,
            })
        end
        -- The player's own place, but only when the page we hold does not already show it: a wrong
        -- place is worse than none, which is why `place` answers nil outside the page.
        local beyond = if present then nil else api.place(player)
        stateEvent:FireClient(player, { Entries = entries, Mine = beyond })
    end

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
