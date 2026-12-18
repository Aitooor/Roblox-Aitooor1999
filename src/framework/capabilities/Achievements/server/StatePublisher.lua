--!strict
-- Achievements/server/StatePublisher: builds achievement snapshot payloads
-- and pushes deduplicated state updates to connected players.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Catalog = require(ReplicatedStorage.Framework.Capability.Achievements.Catalog)

local StatePublisher = {}

export type Dependencies = {
    rules: { any },
    persistence: any,
    progress: any,
    stateEvent: RemoteEvent,
}

export type Instance = {
    push: (player: Player) -> (),
    clear: (player: Player) -> (),
}

local function buildPayload(deps: Dependencies, player: Player): (string, { [string]: any })
    local counts: { [string]: number } = {}
    local unlockedMap: { [string]: boolean } = {}
    for _, rule in ipairs(deps.rules) do
        if counts[rule.Counter] == nil then
            counts[rule.Counter] = deps.progress.get(player, rule.Counter)
        end
        if deps.persistence.hasReward(player, Catalog.rewardKey(rule)) then
            unlockedMap[rule.Id] = true
        end
    end

    local rows = Catalog.snapshot(deps.rules, counts, unlockedMap)
    local parts: { string } = {}
    for _, row in ipairs(rows) do
        table.insert(parts, `{row.Id}={row.Progress}/{row.Target}:{tostring(row.Unlocked)}`)
    end
    return table.concat(parts, ","), { Achievements = rows }
end

function StatePublisher.new(deps: Dependencies): Instance
    local sent: { [Player]: string } = {}

    local function push(player: Player)
        local signature, payload = buildPayload(deps, player)
        if sent[player] == signature then
            return
        end
        sent[player] = signature
        deps.stateEvent:FireClient(player, payload)
    end

    local function clear(player: Player)
        sent[player] = nil
    end

    return {
        push = push,
        clear = clear,
    }
end

return StatePublisher
