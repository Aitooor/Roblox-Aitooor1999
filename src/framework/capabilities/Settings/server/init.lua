--!strict
-- Settings (server): persists player preference toggles via Persistence.setCounter
-- and pushes the current State to the client.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Prefs = require(ReplicatedStorage.Framework.Capability.Settings.Prefs)
local Signal = require(ReplicatedStorage.Framework.Core.Signal)

local Settings = { Id = "Settings" }
local DEFINITION = { Folder = "Settings", Events = { "State" }, Functions = { "Toggle" } }

function Settings.Init(ctx: any): any
    local persistence = ctx.get("Persistence")
    local changed = Signal.new()

    local remotes = ctx.Remotes.server(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local toggleFunction = remotes.Toggle :: RemoteFunction

    local states: { [Player]: Prefs.State } = {}

    local function getState(player: Player): Prefs.State
        local cached = states[player]
        if cached then
            return cached
        end
        local profile = persistence.get(player)
        local loaded = Prefs.fromStats(profile.stats, ctx.Config)
        states[player] = loaded
        return loaded
    end

    local function push(player: Player)
        stateEvent:FireClient(player, getState(player))
    end

    persistence.loaded:connect(function(player: Player, profile: any)
        local stats = if type(profile) == "table" then profile.stats else nil
        states[player] = Prefs.fromStats(stats, ctx.Config)
        push(player)
    end)

    Players.PlayerRemoving:Connect(function(player: Player)
        states[player] = nil
    end)

    local function toggle(player: Player, key: string, override: any?): (boolean, any)
        if not Prefs.isValidKey(key) then
            return false, "unknown setting"
        end
        local typedKey = key :: Prefs.Key
        local current = getState(player)
        local nextState = Prefs.toggle(current, typedKey, override)
        local value = (nextState :: any)[typedKey]
        persistence.setCounter(player, Prefs.counterKey(typedKey), Prefs.toCounterValue(typedKey, value))
        states[player] = nextState
        changed:fire(player, typedKey, value, nextState)
        push(player)
        return true, nextState
    end

    toggleFunction.OnServerInvoke = function(player: Player, key: any, override: any): (boolean, any)
        if type(key) ~= "string" then
            return false, "unknown setting"
        end
        return toggle(player, key, override)
    end

    return {
        changed = changed,
        get = getState,
        toggle = toggle,
        push = push,
    }
end

return Settings
