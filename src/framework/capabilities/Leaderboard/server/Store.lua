--!strict
-- Leaderboard Store: manages OrderedDataStore reads, page caching, and score publishing.

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Board = require(ReplicatedStorage.Framework.Capability.Leaderboard.Board)

local DEFAULT_STORE = "FrameworkBoard_v1"
local PAGE = 100

local Store = {}
Store.PAGE = PAGE

export type Options = {
    storeName: string?,
    cacheSeconds: number,
    log: any,
}

function Store.new(options: Options)
    local log = options.log
    local cacheSeconds = options.cacheSeconds

    local ok, store: any = pcall(function()
        return DataStoreService:GetOrderedDataStore(options.storeName or DEFAULT_STORE)
    end)
    if not ok then
        log:error(`Leaderboard: no store, the board will stay empty ({store})`)
        store = nil
    end

    local cached: { entries: { Board.Entry }, at: number } = { entries = {}, at = 0 }
    local published: { [Player]: number } = {}

    Players.PlayerRemoving:Connect(function(player: Player)
        published[player] = nil
    end)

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

    local function publish(player: Player, score: number): number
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
    end

    return {
        page = page,
        publish = publish,
    }
end

return Store
