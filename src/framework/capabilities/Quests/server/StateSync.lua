--!strict
-- StateSync: builds quest state snapshots and pushes changes to connected players.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Board = require(ReplicatedStorage.Framework.Capability.Quests.Board)

local StateSync = {}

export type Dependencies = {
    quests: { any },
    progress: any,
    persistence: any,
    stateEvent: RemoteEvent,
}

function StateSync.new(deps: Dependencies)
    local sent: { [Player]: string } = {}
    local watched: { [Player]: { any } } = {}

    local function buildPayload(player: Player): (string, { [string]: any })
        local counts: { [string]: number } = {}
        local claimedMap: { [string]: boolean } = {}
        for _, quest in ipairs(deps.quests) do
            if counts[quest.Counter] == nil then
                counts[quest.Counter] = deps.progress.get(player, quest.Counter)
            end
            if deps.persistence.hasReward(player, Board.rewardKey(quest)) then
                claimedMap[quest.Id] = true
            end
        end

        local rows = Board.snapshot(deps.quests, counts, claimedMap)
        local parts: { string } = {}
        for _, row in ipairs(rows) do
            table.insert(parts, `{row.Id}={row.Progress}/{row.Target}:{tostring(row.Claimed)}`)
        end
        return table.concat(parts, ","), { Quests = rows }
    end

    local function push(player: Player)
        local signature, payload = buildPayload(player)
        if sent[player] == signature then
            return
        end
        sent[player] = signature
        deps.stateEvent:FireClient(player, payload)
    end

    local function attach(player: Player)
        push(player)
        watched[player] = {
            deps.progress.changed:connect(function(changedPlayer: Player)
                if changedPlayer == player then
                    push(player)
                end
            end),
        }
    end

    local function detach(player: Player)
        sent[player] = nil
        local connections = watched[player]
        if connections then
            for _, connection in ipairs(connections) do
                connection:Disconnect()
            end
            watched[player] = nil
        end
    end

    return {
        push = push,
        attach = attach,
        detach = detach,
    }
end

return StateSync
