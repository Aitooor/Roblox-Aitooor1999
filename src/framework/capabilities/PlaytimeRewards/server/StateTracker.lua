--!strict
-- Tracks per-player session join time, gift unlock snapshots, and deduplicated
-- RemoteEvent state pushes for PlaytimeRewards.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Gifts = require(ReplicatedStorage.Framework.Capability.PlaytimeRewards.Gifts)

local StateTracker = {}

export type Tracker = {
    rewardKey: (giftId: string) -> string,
    ensureJoined: (player: Player) -> (),
    elapsedFor: (player: Player) -> number,
    buildSnapshot: (player: Player) -> { Gifts.GiftSnapshot },
    push: (player: Player) -> (),
    invalidate: (player: Player) -> (),
    remove: (player: Player) -> (),
}

local function rewardKey(giftId: string): string
    return `playtime_gift:{giftId}`
end

local function signatureOf(rows: { Gifts.GiftSnapshot }): string
    local parts: { string } = {}
    for _, entry in ipairs(rows) do
        local flag = if entry.Claimed then "C" elseif entry.Claimable then "U" else tostring(entry.RemainingSeconds)
        table.insert(parts, `{entry.Id}:{flag}`)
    end
    return table.concat(parts, "|")
end

function StateTracker.new(gifts: { any }, persistence: any, stateEvent: RemoteEvent): Tracker
    local joinedAt: { [Player]: number } = {}
    local lastSignature: { [Player]: string } = {}

    local function ensureJoined(player: Player)
        if joinedAt[player] == nil then
            joinedAt[player] = os.time()
        end
    end

    local function elapsedFor(player: Player): number
        local started = joinedAt[player]
        if started == nil then
            started = os.time()
            joinedAt[player] = started
        end
        return math.max(0, os.time() - started)
    end

    local function claimedMapFor(player: Player): { [string]: boolean }
        local map: { [string]: boolean } = {}
        for _, gift in ipairs(gifts) do
            if persistence.hasReward(player, rewardKey(gift.Id)) then
                map[gift.Id] = true
            end
        end
        return map
    end

    local function buildSnapshot(player: Player): { Gifts.GiftSnapshot }
        return Gifts.snapshot(gifts, elapsedFor(player), claimedMapFor(player))
    end

    local function push(player: Player)
        if not player:IsDescendantOf(Players) then
            return
        end
        local rows = buildSnapshot(player)
        local sig = signatureOf(rows)
        if lastSignature[player] == sig then
            return
        end
        lastSignature[player] = sig
        stateEvent:FireClient(player, {
            Elapsed = elapsedFor(player),
            Gifts = rows,
        })
    end

    return {
        rewardKey = rewardKey,
        ensureJoined = ensureJoined,
        elapsedFor = elapsedFor,
        buildSnapshot = buildSnapshot,
        push = push,
        invalidate = function(player: Player)
            lastSignature[player] = nil
        end,
        remove = function(player: Player)
            joinedAt[player] = nil
            lastSignature[player] = nil
        end,
    }
end

return StateTracker
