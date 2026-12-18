--!strict
-- Fishing (server): validates the cast/reel window, grades the timing, rolls the catch and pays coins.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Catch = require(ReplicatedStorage.Framework.Capability.Fishing.Catch)
local Signal = require(ReplicatedStorage.Framework.Core.Signal)
local Session = require(script.Session)

local Fishing = { Id = "Fishing" }
local DEFINITION = { Folder = "Fishing", Events = { "Caught" }, Functions = { "Reel" } }

function Fishing.Init(ctx: any): any
    local config = Catch.normalise(ctx.Config)
    local economy = ctx.get("Economy")
    local caught = Signal.new()
    local remotes = ctx.Remotes.server(DEFINITION)
    local caughtEvent = remotes.Caught :: RemoteEvent
    local reelFunction = remotes.Reel :: RemoteFunction
    local luckMeter: any = nil
    local session = Session.new(config)

    reelFunction.OnServerInvoke = function(player: Player, cursor: any): (boolean, any)
        local luck = luckMeter and luckMeter.getLuck(player) or 1
        local result = session.reel(player, cursor, luck)
        if not result then
            return false, "missed"
        end
        economy.add(player, result.ValueCoins, "fishing_catch")
        caught:fire(player, result)
        caughtEvent:FireClient(player, result)
        return true, result
    end

    Players.PlayerRemoving:Connect(session.clear)

    return {
        caught = caught,
        config = config,
        setLuckMeter = function(api: any)
            luckMeter = api
        end,
    }
end

function Fishing.Start(ctx: any, api: any)
    local luckMeter = ctx.get("LuckMeter")
    if luckMeter then
        api.setLuckMeter(luckMeter)
    end
end

return Fishing
