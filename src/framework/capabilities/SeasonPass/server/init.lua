--!strict
-- SeasonPass (server): reads XP from a configured Progress counter, lets players claim
-- unlocked tier coin rewards via Economy, and persists claims via Persistence.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tiers = require(ReplicatedStorage.Framework.Capability.SeasonPass.Tiers)

local SeasonPass = { Id = "SeasonPass" }
local DEFINITION = { Folder = "SeasonPass", Events = { "State" }, Functions = { "Claim" } }

function SeasonPass.Init(ctx: any): any
    local persistence = ctx.get("Persistence")
    local economy = ctx.get("Economy")
    local progress = ctx.get("Progress")

    local tiers = Tiers.normalise(ctx.Config)
    local counter = Tiers.counter(ctx.Config)

    local remotes = ctx.Remotes.server(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local claimFunction = remotes.Claim :: RemoteFunction

    local sent: { [Player]: string } = {}

    local function buildPayload(player: Player): (string, { [string]: any })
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

    local function push(player: Player)
        local signature, payload = buildPayload(player)
        if sent[player] == signature then
            return
        end
        sent[player] = signature
        stateEvent:FireClient(player, payload)
    end

    local function claim(player: Player, tierId: any): (boolean, string?, number)
        if type(tierId) ~= "string" then
            return false, "invalid tier id", 0
        end
        local tier = Tiers.find(tiers, tierId)
        if not tier then
            return false, "unknown tier", 0
        end

        local key = Tiers.rewardKey(tier)
        if persistence.hasReward(player, key) then
            return false, "already claimed", 0
        end

        local xp = progress.get(player, counter)
        if not Tiers.canClaim(tier, xp, false) then
            return false, "tier locked", 0
        end

        persistence.markReward(player, key)
        if tier.RewardCoins > 0 then
            economy.add(player, tier.RewardCoins, "season_pass")
        end
        push(player)
        return true, nil, tier.RewardCoins
    end

    claimFunction.OnServerInvoke = function(player: Player, tierId: any): (boolean, string?, number)
        return claim(player, tierId)
    end

    local removingConn = Players.PlayerRemoving:Connect(function(player: Player)
        sent[player] = nil
    end)

    return {
        tiers = tiers,
        counter = counter,
        claim = claim,
        push = push,
        persistence = persistence,
        progress = progress,
        connections = { removingConn } :: { any },
    }
end

function SeasonPass.Start(_ctx: any, api: any)
    local loadedConn = api.persistence.loaded:connect(function(player: Player)
        api.push(player)
    end)
    local changedConn = api.progress.changed:connect(function(player: Player, changedCounter: string)
        if changedCounter == api.counter then
            api.push(player)
        end
    end)

    table.insert(api.connections, loadedConn)
    table.insert(api.connections, changedConn)

    for _, player in ipairs(Players:GetPlayers()) do
        api.push(player)
    end
end

function SeasonPass.Destroy(_ctx: any, api: any)
    for _, conn in ipairs(api.connections) do
        if type(conn.Disconnect) == "function" then
            conn:Disconnect()
        elseif type(conn.disconnect) == "function" then
            conn:disconnect()
        end
    end
    table.clear(api.connections)
end

return SeasonPass
