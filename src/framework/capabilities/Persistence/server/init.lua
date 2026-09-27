--!strict
-- Persistence (server): a profile per player, stored automatically. It probes the
-- DataStore once; when Roblox cannot store anything it keeps the game running in
-- memory and says why. Nothing here needs a human to enable, create or configure.
--
-- A profile is only ever written when it was loaded: `get` waits (bounded) for the
-- async load, and `save` refuses to persist a profile that is not ready. That is
-- what stops a fast pickup, or a fast leave, from wiping a real save.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Backend = require(ReplicatedStorage.Framework.Capabilities.Persistence.Backend)
local Schema = require(ReplicatedStorage.Framework.Capabilities.Persistence.Schema)
local Signal = require(ReplicatedStorage.Framework.Core.Signal)
local DataStoreBackend = require(script.DataStoreBackend)
local MemoryBackend = require(script.MemoryBackend)

local Persistence = { Id = "Persistence" }

local DEFAULT_STORE = "FrameworkProfiles_v1"
local SAVE_ATTEMPTS = 3
local LOAD_TIMEOUT_SECONDS = 10

local SESSION = if game.JobId ~= "" then game.JobId else `studio_{os.time()}`

local function keyFor(player: Player): string
    return `player_{player.UserId}`
end

local function settingsFrom(config: any): any
    if type(config) == "table" and type(config.Persistence) == "table" then
        return config.Persistence
    end
    return {}
end

-- Opens the store and proves it really works: Studio without API access opens a
-- store and then fails on the first call, so a probe read is the honest test.
local function openBackend(setting: any, storeName: string, log: any): any
    local ok, dataStore = pcall(function()
        return DataStoreBackend.new(storeName, SESSION)
    end)
    local probe: Backend.Probe = { ok = ok, error = if ok then nil else tostring(dataStore) }

    if probe.ok then
        local _, err = dataStore:load("__probe__")
        if err ~= nil then
            probe = { ok = false, error = err }
        end
    end

    local choice = Backend.resolve(setting, probe)
    if choice.reason then
        log:warn(choice.reason)
    end
    if choice.name == "Memory" then
        return MemoryBackend.new()
    end
    return dataStore
end

function Persistence.Init(ctx: any): any
    local settings = settingsFrom(ctx.Config)
    local log = ctx.Logger
    local backend = openBackend(settings.Backend, settings.Store or DEFAULT_STORE, log)

    local cache: { [Player]: Schema.Profile } = {}
    local ready: { [Player]: boolean } = {}
    local loaded = Signal.new()

    -- Waits for the async load, so a write can never land on an empty profile.
    local function get(player: Player): Schema.Profile
        local profile = cache[player]
        if profile then
            return profile
        end

        local deadline = os.clock() + LOAD_TIMEOUT_SECONDS
        while cache[player] == nil and os.clock() < deadline do
            task.wait(0.05)
        end

        profile = cache[player]
        if profile then
            return profile
        end

        log:error(`{player.Name} is not loaded; changes will not be saved`)
        profile = Schema.empty()
        cache[player] = profile
        return profile
    end

    -- Refuses to persist a profile that was never loaded: that would wipe the real
    -- one. Retries, and never throws, so a failed save cannot end a session.
    local function save(player: Player): boolean
        local profile = cache[player]
        if not profile or not ready[player] then
            return true
        end
        for attempt = 1, SAVE_ATTEMPTS do
            local ok, err = backend:save(keyFor(player), profile)
            if ok then
                return true
            end
            if attempt == SAVE_ATTEMPTS then
                log:error(`could not save {player.Name}: {err}`)
            else
                task.wait(attempt)
            end
        end
        return false
    end

    local function load(player: Player)
        local raw, err = backend:load(keyFor(player))
        if err ~= nil then
            log:error(`could not load {player.Name}: {err}`)
        end
        cache[player] = Schema.migrate(raw)
        ready[player] = true
        loaded:fire(player, cache[player])
    end

    Players.PlayerAdded:Connect(load)
    for _, player in ipairs(Players:GetPlayers()) do
        task.spawn(load, player)
    end
    Players.PlayerRemoving:Connect(function(player: Player)
        save(player)
        backend:release(keyFor(player))
        cache[player] = nil
        ready[player] = nil
    end)
    game:BindToClose(function()
        for _, player in ipairs(Players:GetPlayers()) do
            save(player)
            backend:release(keyFor(player))
        end
    end)

    return {
        backend = backend.name,
        loaded = loaded,
        get = get,
        setCoins = function(player: Player, coins: number): Schema.Profile
            local updated = Schema.withCoins(get(player), coins)
            cache[player] = updated
            return updated
        end,
        setCounter = function(player: Player, counter: string, value: number): Schema.Profile
            local updated = Schema.withCounter(get(player), counter, value)
            cache[player] = updated
            return updated
        end,
        hasReward = function(player: Player, id: string): boolean
            return Schema.hasReward(get(player), id)
        end,
        markReward = function(player: Player, id: string): Schema.Profile
            local updated = Schema.markReward(get(player), id)
            cache[player] = updated
            return updated
        end,
        save = save,
        -- Puts a profile back exactly as it was, so a caller that could not persist
        -- a change can undo it in memory instead of leaving a half-applied grant.
        restore = function(player: Player, profile: Schema.Profile)
            cache[player] = profile
        end,
    }
end

function Persistence.Start(ctx: any, api: any)
    local settings = settingsFrom(ctx.Config)
    local interval = tonumber(settings.AutosaveSeconds) or 60

    task.spawn(function()
        while true do
            task.wait(interval)
            for _, player in ipairs(Players:GetPlayers()) do
                api.save(player)
            end
        end
    end)
end

return Persistence
