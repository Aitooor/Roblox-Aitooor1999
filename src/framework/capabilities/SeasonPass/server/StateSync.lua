--!strict
-- SeasonPass server state snapshot builder and deduplicated client replication.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tiers = require(ReplicatedStorage.Framework.Capability.SeasonPass.Tiers)

export type StateDeps = {
    tiers: { any },
    counter: string,
    progress: any,
    persistence: any,
    stateEvent: RemoteEvent,
}

local StateSync = {}

function StateSync.buildPayload(
    player: Player,
    tiers: { any },
    counter: string,
    progress: any,
    persistence: any
): (string, { [string]: any })
    local xp = progress.get(player, counter)
    local claimedMap: { [string]: boolean } = {}
    for _, tier in ipairs(tiers) do
        if persistence.hasReward(player, Tiers.rewardKey(tier)) then
            claimedMap[tier.Id] = true
        end
    end

    local rows = Tiers.snapshot(tiers, xp, claimedMap)
    local parts: { string } = {}
    for _, row in ipairs(rows) do
        table.insert(parts, `{row.Id}={row.CurrentXp}/{row.Xp}:{tostring(row.Claimed)}`)
    end
    return table.concat(parts, ","), { Counter = counter, Xp = xp, Tiers = rows }
end

function StateSync.createPusher(deps: StateDeps): ((Player) -> (), (Player) -> ())
    local sent: { [Player]: string } = {}

    local function push(player: Player)
        local signature, payload =
            StateSync.buildPayload(player, deps.tiers, deps.counter, deps.progress, deps.persistence)
        if sent[player] == signature then
            return
        end
        sent[player] = signature
        deps.stateEvent:FireClient(player, payload)
    end

    local function clear(player: Player)
        sent[player] = nil
    end

    return push, clear
end

return StateSync
