--!strict
-- Persistence (server): a profile per player, stored automatically. It probes the
-- DataStore once; when Roblox cannot store anything it keeps the game running in
-- memory and says why. Nothing here needs a human to enable, create or configure.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Schema = require(ReplicatedStorage.Framework.Capability.Persistence.Schema)
local BackendLoader = require(script.BackendLoader)
local ProfileStore = require(script.ProfileStore)

local Persistence = { Id = "Persistence" }

function Persistence.Init(ctx: any): any
    local settings = BackendLoader.settingsFrom(ctx.Config)
    local backend = BackendLoader.open(settings.Backend, settings.Store, ctx.Logger)
    local store = ProfileStore.new(backend, ctx.Logger)

    Players.PlayerAdded:Connect(store.load)
    for _, player in ipairs(Players:GetPlayers()) do
        task.spawn(store.load, player)
    end
    Players.PlayerRemoving:Connect(function(player: Player)
        store.release(player)
    end)
    game:BindToClose(function()
        for _, player in ipairs(Players:GetPlayers()) do
            store.release(player, true)
        end
    end)

    return {
        backend = backend.name,
        loaded = store.loaded,
        get = store.get,
        setCoins = function(player: Player, coins: number): Schema.Profile
            return store.put(player, Schema.withCoins(store.get(player), coins))
        end,
        setCounter = function(player: Player, counter: string, value: number): Schema.Profile
            return store.put(player, Schema.withCounter(store.get(player), counter, value))
        end,
        hasReward = function(player: Player, id: string): boolean
            return Schema.hasReward(store.get(player), id)
        end,
        markReward = function(player: Player, id: string): Schema.Profile
            return store.put(player, Schema.markReward(store.get(player), id))
        end,
        save = store.save,
        -- Puts a profile back exactly as it was, so a caller that could not persist
        -- a change can undo it in memory instead of leaving a half-applied grant.
        restore = function(player: Player, profile: Schema.Profile)
            store.put(player, profile)
        end,
    }
end

function Persistence.Start(ctx: any, api: any)
    local interval = BackendLoader.autosaveInterval(ctx.Config)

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
