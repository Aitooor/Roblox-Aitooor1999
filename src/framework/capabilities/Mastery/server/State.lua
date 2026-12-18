--!strict
-- Mastery (server state): per-player Levels instances, persistence sync, and remote push.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Levels = require(ReplicatedStorage.Framework.Capability.Mastery.Levels)

local State = {}

function State.new(deps: any): any
    local trackDefs: { any } = if type(deps.tracks) == "table" then deps.tracks else {}
    local byPlayer: { [Player]: any } = {}
    local persistence: any = nil

    local function forPlayer(player: Player): any
        local st = byPlayer[player]
        if not st then
            st = Levels.new(trackDefs)
            if persistence and type(persistence.get) == "function" then
                st.hydrate(persistence.get(player, "Mastery"))
            end
            byPlayer[player] = st
        end
        return st
    end

    local function push(player: Player)
        local st = forPlayer(player)
        deps.stateEvent:FireClient(player, st.snapshot())
    end

    local function registerTrack(def: any)
        table.insert(trackDefs, def)
        for _, st in pairs(byPlayer) do
            st.registerTrack(def)
        end
    end

    local function addXp(player: Player, trackId: string, amount: number): any
        local st = forPlayer(player)
        local result = st.addXp(trackId, amount)
        if persistence and type(persistence.set) == "function" then
            persistence.set(player, "Mastery", st.serialize())
        end
        push(player)
        if result.LeveledUp then
            deps.leveledUpEvent:FireClient(player, result)
            deps.leveledUpSignal:fire(player, result)
        end
        return result
    end

    return {
        setPersistence = function(api: any)
            persistence = api
        end,
        registerTrack = registerTrack,
        addXp = addXp,
        getProgress = function(player: Player, trackId: string)
            return forPlayer(player).getProgress(trackId)
        end,
        getLevel = function(player: Player, trackId: string): number
            return forPlayer(player).getProgress(trackId).Level
        end,
        push = push,
        clear = function(player: Player)
            byPlayer[player] = nil
        end,
    }
end

return State
