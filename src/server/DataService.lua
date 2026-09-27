--!strict
-- Owns per-player data (coins, orbs) and persists it to a DataStore.
-- Loads on join, autosaves, and saves on leave and on server shutdown.

local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Remotes = require(ReplicatedStorage.Shared.Remotes)

local DataService = {}

type PlayerData = {
    coins: number,
    orbs: number,
}

local store = DataStoreService:GetDataStore("PlayerData_v1")
local cache: { [Player]: PlayerData } = {}
local remotes = Remotes.server()

local coinsRemote = remotes.CoinsChanged :: RemoteEvent
local orbsRemote = remotes.OrbsChanged :: RemoteEvent
local getDataRemote = remotes.GetData :: RemoteFunction

local function keyFor(player: Player): string
    return `player_{player.UserId}`
end

local function emptyData(): PlayerData
    return { coins = 0, orbs = 0 }
end

local function push(player: Player, data: PlayerData)
    coinsRemote:FireClient(player, data.coins)
    orbsRemote:FireClient(player, data.orbs)
end

function DataService.get(player: Player): PlayerData
    local data = cache[player]
    if not data then
        data = emptyData()
        cache[player] = data
    end
    return data
end

-- Awards an orb: adds its coin value and increments the collected counter.
function DataService.addOrb(player: Player, value: number)
    local data = DataService.get(player)
    data.coins += value
    data.orbs += 1
    push(player, data)
end

local function load(player: Player)
    local data = emptyData()
    local ok, result = pcall(function()
        return store:GetAsync(keyFor(player))
    end)
    if ok and typeof(result) == "table" then
        data.coins = tonumber(result.coins) or 0
        data.orbs = tonumber(result.orbs) or 0
    elseif not ok then
        warn(`[DataService] load failed for {player.Name}: {result}`)
    end
    cache[player] = data
    push(player, data)
end

local function save(player: Player)
    local data = cache[player]
    if not data then
        return
    end
    local ok, err = pcall(function()
        store:SetAsync(keyFor(player), { coins = data.coins, orbs = data.orbs })
    end)
    if not ok then
        warn(`[DataService] save failed for {player.Name}: {err}`)
    end
end

function DataService.Init()
    getDataRemote.OnServerInvoke = function(player: Player)
        local data = DataService.get(player)
        return { coins = data.coins, orbs = data.orbs }
    end

    Players.PlayerAdded:Connect(load)
    for _, player in Players:GetPlayers() do
        task.spawn(load, player)
    end

    Players.PlayerRemoving:Connect(function(player: Player)
        save(player)
        cache[player] = nil
    end)

    game:BindToClose(function()
        for _, player in Players:GetPlayers() do
            save(player)
        end
    end)
end

function DataService.Start()
    task.spawn(function()
        while true do
            task.wait(Config.AutosaveIntervalSeconds)
            for _, player in Players:GetPlayers() do
                save(player)
            end
        end
    end)
end

return DataService
