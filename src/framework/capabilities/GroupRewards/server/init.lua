--!strict
-- GroupRewards (server): Group Chest + Community Like-Goal rewards paid via Economy.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Rewards = require(ReplicatedStorage.Framework.Capability.GroupRewards.Rewards)
local Signal = require(ReplicatedStorage.Framework.Core.Signal)
local ClaimLogic = require(script.ClaimLogic)

local GroupRewards = { Id = "GroupRewards" }
local DEFINITION = { Folder = "GroupRewards", Events = { "State" }, Functions = { "Claim" } }

function GroupRewards.Init(ctx: any): any
    local economy = ctx.get("Economy")
    local settings: any = if type(ctx.Config) == "table" then ctx.Config.GroupRewards else nil
    local config = Rewards.normalise(settings)
    local remotes = ctx.Remotes.server(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local claimFunction = remotes.Claim :: RemoteFunction
    local claimed = Signal.new()
    local likes = 0

    local logic: any
    local function push(player: Player)
        stateEvent:FireClient(player, logic.snapshot(player))
    end
    logic = ClaimLogic.new(config, economy, function(): number
        return likes
    end, function(player: Player, id: string, coins: number)
        claimed:fire(player, id, coins)
        push(player)
    end)

    claimFunction.OnServerInvoke = function(player: Player, id: any): (boolean, string?, number)
        return logic.claim(player, id)
    end
    local addedConn = Players.PlayerAdded:Connect(push)
    local removingConn = Players.PlayerRemoving:Connect(logic.remove)

    return {
        claimed = claimed,
        status = logic.snapshot,
        claim = logic.claim,
        setLikeCount = function(count: number)
            likes = math.max(0, count)
            for _, player in ipairs(Players:GetPlayers()) do
                push(player)
            end
        end,
        stop = function()
            addedConn:Disconnect()
            removingConn:Disconnect()
        end,
    }
end

function GroupRewards.Destroy(_ctx: any, api: any)
    api.stop()
end

return GroupRewards
