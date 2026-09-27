--!strict
-- Persistence (server): a profile per player, stored automatically. It probes the
-- DataStore once; when Roblox cannot store anything it keeps the game running in
-- memory and says why. Nothing here needs a human to enable, create or configure.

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
    local ok, dataStore = pcall(DataStoreBackend.new, storeName)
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
    local loaded = Signal.new()

    local function get(player: Player): Schema.Profile
        local profile = cache[player]
        if not profile then
            profile = Schema.empty()
            cache[player] = profile
        end
        return profile
    end

    -- Saves with retries and never throws, so a failed save cannot end a session.
    local function save(player: Player): boolean
        local profile = cache[player]
        if not profile then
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
        loaded:fire(player, cache[player])
    end

    Players.PlayerAdded:Connect(load)
    for _, player in ipairs(Players:GetPlayers()) do
        task.spawn(load, player)
    end
    Players.PlayerRemoving:Connect(function(player: Player)
        save(player)
        cache[player] = nil
    end)
    game:BindToClose(function()
        for _, player in ipairs(Players:GetPlayers()) do
            save(player)
        end
    end)

    return {
        backend = backend.name,
        loaded = loaded,
        get = get,
        update = function(player: Player, patch: { [string]: number }): Schema.Profile
            local updated = Schema.patch(get(player), patch)
            cache[player] = updated
            return updated
        end,
        markReward = function(player: Player, id: string): Schema.Profile
            local updated = Schema.markReward(get(player), id)
            cache[player] = updated
            return updated
        end,
        save = save,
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
