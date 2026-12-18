--!strict
-- SeasonPass (server): reads XP from a configured Progress counter, lets players claim
-- unlocked tier coin rewards via Economy, and persists claims via Persistence.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tiers = require(ReplicatedStorage.Framework.Capability.SeasonPass.Tiers)
local StateSync = require(script.StateSync)
local ClaimHandler = require(script.ClaimHandler)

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

    local push, clearSent = StateSync.createPusher({
        tiers = tiers,
        counter = counter,
        progress = progress,
        persistence = persistence,
        stateEvent = stateEvent,
    })

    local claimDeps = {
        tiers = tiers,
        counter = counter,
        persistence = persistence,
        progress = progress,
        economy = economy,
        push = push,
    }

    local function claim(player: Player, tierId: any): (boolean, string?, number)
        return ClaimHandler.claim(claimDeps, player, tierId)
    end

    claimFunction.OnServerInvoke = function(player: Player, tierId: any): (boolean, string?, number)
        return claim(player, tierId)
    end

    local removingConn = Players.PlayerRemoving:Connect(function(player: Player)
        clearSent(player)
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
