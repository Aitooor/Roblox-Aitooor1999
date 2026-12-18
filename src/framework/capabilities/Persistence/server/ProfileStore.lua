--!strict
-- In-memory profile cache and bounded load/save lifecycle for Persistence.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Schema = require(ReplicatedStorage.Framework.Capability.Persistence.Schema)
local Signal = require(ReplicatedStorage.Framework.Core.Signal)

local ProfileStore = {}

local SAVE_ATTEMPTS = 3
local LOAD_TIMEOUT_SECONDS = 10

local function keyFor(player: Player): string
    return `player_{player.UserId}`
end

function ProfileStore.new(backend: any, log: any)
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

    local function release(player: Player, keepCache: boolean?)
        save(player)
        backend:release(keyFor(player))
        if not keepCache then
            cache[player] = nil
            ready[player] = nil
        end
    end

    return {
        loaded = loaded,
        get = get,
        save = save,
        load = load,
        release = release,
        put = function(player: Player, profile: Schema.Profile): Schema.Profile
            cache[player] = profile
            return profile
        end,
    }
end

return ProfileStore
