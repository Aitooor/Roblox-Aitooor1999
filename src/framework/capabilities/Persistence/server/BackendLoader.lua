--!strict
-- Resolves configuration and selects the DataStore or in-memory backend after
-- probing DataStore availability once at startup.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Backend = require(ReplicatedStorage.Framework.Capability.Persistence.Backend)
local DataStoreBackend = require(script.Parent.DataStoreBackend)
local MemoryBackend = require(script.Parent.MemoryBackend)

local BackendLoader = {}

local DEFAULT_STORE = "FrameworkProfiles_v1"
local DEFAULT_AUTOSAVE_SECONDS = 60
local SESSION = if game.JobId ~= "" then game.JobId else `studio_{os.time()}`

function BackendLoader.settingsFrom(config: any): any
    if type(config) == "table" and type(config.Persistence) == "table" then
        return config.Persistence
    end
    return {}
end

function BackendLoader.autosaveInterval(config: any): number
    local settings = BackendLoader.settingsFrom(config)
    return tonumber(settings.AutosaveSeconds) or DEFAULT_AUTOSAVE_SECONDS
end

function BackendLoader.open(setting: any, storeName: any, log: any): any
    local resolvedStore = storeName or DEFAULT_STORE
    local ok, dataStore = pcall(function()
        return DataStoreBackend.new(resolvedStore, SESSION)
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

return BackendLoader
