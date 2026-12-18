--!strict
-- PlaytimeRewards (server): tracks session join time per player, unlocks playtime
-- milestones, and pays coin rewards via Economy + Persistence.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Gifts = require(ReplicatedStorage.Framework.Capability.PlaytimeRewards.Gifts)
local StateTracker = require(script.StateTracker)
local ClaimHandler = require(script.ClaimHandler)

local PlaytimeRewards = { Id = "PlaytimeRewards" }
local DEFINITION = { Folder = "PlaytimeRewards", Events = { "State" }, Functions = { "Claim" } }

local REFRESH_SECONDS = 5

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

    local tracker = StateTracker.new(gifts, persistence, stateEvent)
    local claim = ClaimHandler.new(gifts, persistence, economy, tracker)
    local running = true

    local loadedConn = persistence.loaded:connect(function(player: Player)
        tracker.ensureJoined(player)
        tracker.invalidate(player)
        tracker.push(player)
    end)

    local addedConn = Players.PlayerAdded:Connect(function(player: Player)
        tracker.ensureJoined(player)
    end)

    for _, player in ipairs(Players:GetPlayers()) do
        tracker.ensureJoined(player)
    end

    local removingConn = Players.PlayerRemoving:Connect(function(player: Player)
        tracker.remove(player)
    end)

    claimFunction.OnServerInvoke = function(player: Player, giftId: any): (boolean, string?, number)
        return claim(player, giftId)
    end

    return {
        status = tracker.buildSnapshot,
        claim = claim,
        push = tracker.push,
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
