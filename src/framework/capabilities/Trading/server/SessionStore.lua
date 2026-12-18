--!strict
-- SessionStore: tracks active trade sessions indexed by participating players.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Session = require(ReplicatedStorage.Framework.Capability.Trading.Session)
local StateSync = require(script.Parent.StateSync)

local SessionStore = {}

export type Store = {
    start: (playerA: Player, playerB: Player) -> (boolean, string?, Session.State?),
    get: (player: Player) -> Session.State?,
    clear: (session: Session.State) -> (),
}

function SessionStore.new(sync: StateSync.Controller): Store
    local sessionsByPlayer: { [Player]: Session.State } = {}
    local nextId = 0

    local function clear(session: Session.State)
        if sessionsByPlayer[session.PlayerA] == session then
            sessionsByPlayer[session.PlayerA] = nil
        end
        if sessionsByPlayer[session.PlayerB] == session then
            sessionsByPlayer[session.PlayerB] = nil
        end
    end

    local function start(playerA: Player, playerB: Player): (boolean, string?, Session.State?)
        if playerA == playerB then
            return false, "cannot trade with self", nil
        end
        if sessionsByPlayer[playerA] ~= nil or sessionsByPlayer[playerB] ~= nil then
            return false, "player already in a trade", nil
        end
        nextId += 1
        local session = Session.create(playerA, playerB, `trade_{nextId}`)
        sessionsByPlayer[playerA] = session
        sessionsByPlayer[playerB] = session
        sync.pushSession(session, nil)
        return true, nil, session
    end

    local function get(player: Player): Session.State?
        return sessionsByPlayer[player]
    end

    return {
        start = start,
        get = get,
        clear = clear,
    }
end

return SessionStore
