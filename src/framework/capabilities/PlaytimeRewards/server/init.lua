--!strict
-- PlaytimeRewards (server): tracks session join time per player, unlocks playtime
-- milestones, and pays coin rewards via Economy + Persistence.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Gifts = require(ReplicatedStorage.Framework.Capability.PlaytimeRewards.Gifts)

local PlaytimeRewards = { Id = "PlaytimeRewards" }
local DEFINITION = { Folder = "PlaytimeRewards", Events = { "State" }, Functions = { "Claim" } }

local REFRESH_SECONDS = 5

local function rewardKey(giftId: string): string
    return `playtime_gift:{giftId}`
end

function PlaytimeRewards.Init(ctx: any): any
    local persistence = ctx.get("Persistence")
    local economy = ctx.get("Economy")

    local settings: any = {}
    if type(ctx.Config) == "table" and type(ctx.Config.PlaytimeRewards) == "table" then
        settings = ctx.Config.PlaytimeRewards
    end
    local gifts = Gifts.normalise(settings.Gifts)

    local remotes = ctx.Remotes.server(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local claimFunction = remotes.Claim :: RemoteFunction

    local joinedAt: { [Player]: number } = {}
    local lastSignature: { [Player]: string } = {}
    local running = true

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

    local function signatureOf(rows: { Gifts.GiftSnapshot }): string
        local parts: { string } = {}
        for _, entry in ipairs(rows) do
            local flag = if entry.Claimed then "C" elseif entry.Claimable then "U" else tostring(entry.RemainingSeconds)
            table.insert(parts, `{entry.Id}:{flag}`)
        end
        return table.concat(parts, "|")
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

    local function claim(player: Player, giftId: any): (boolean, string?, number)
        if type(giftId) ~= "string" or giftId == "" then
            return false, "invalid gift id", 0
        end
        local gift = Gifts.find(gifts, giftId)
        if not gift then
            return false, "unknown gift", 0
        end
        local key = rewardKey(gift.Id)
        if persistence.hasReward(player, key) then
            return false, "already claimed", 0
        end
        local elapsed = elapsedFor(player)
        if not Gifts.isUnlocked(elapsed, gift) then
            return false, "not unlocked yet", 0
        end

        -- Mark claimed before paying coins so a crash cannot double-pay.
        persistence.markReward(player, key)
        economy.add(player, gift.Coins, "playtime_reward")
        lastSignature[player] = nil
        push(player)
        return true, nil, gift.Coins
    end

    local loadedConn = persistence.loaded:connect(function(player: Player)
        if joinedAt[player] == nil then
            joinedAt[player] = os.time()
        end
        lastSignature[player] = nil
        push(player)
    end)

    local addedConn = Players.PlayerAdded:Connect(function(player: Player)
        if joinedAt[player] == nil then
            joinedAt[player] = os.time()
        end
    end)

    for _, player in ipairs(Players:GetPlayers()) do
        if joinedAt[player] == nil then
            joinedAt[player] = os.time()
        end
    end

    local removingConn = Players.PlayerRemoving:Connect(function(player: Player)
        joinedAt[player] = nil
        lastSignature[player] = nil
    end)

    claimFunction.OnServerInvoke = function(player: Player, giftId: any): (boolean, string?, number)
        return claim(player, giftId)
    end

    return {
        status = buildSnapshot,
        claim = claim,
        push = push,
        isRunning = function(): boolean
            return running
        end,
        stop = function()
            running = false
            loadedConn:Disconnect()
            addedConn:Disconnect()
            removingConn:Disconnect()
        end,
    }
end

function PlaytimeRewards.Start(_ctx: any, api: any)
    task.spawn(function()
        while api.isRunning() do
            task.wait(REFRESH_SECONDS)
            if not api.isRunning() then
                break
            end
            for _, player in ipairs(Players:GetPlayers()) do
                api.push(player)
            end
        end
    end)
end

function PlaytimeRewards.Destroy(_ctx: any, api: any)
    api.stop()
end

return PlaytimeRewards
