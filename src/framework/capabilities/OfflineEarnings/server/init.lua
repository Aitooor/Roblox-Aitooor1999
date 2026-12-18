--!strict
-- OfflineEarnings (server): the host passes the time a player was last seen; the server works out
-- the payout from its own clock, offers it, and grants it once on claim.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Payout = require(ReplicatedStorage.Framework.Capability.OfflineEarnings.Payout)
local Signal = require(ReplicatedStorage.Framework.Core.Signal)

local OfflineEarnings = { Id = "OfflineEarnings" }
local DEFINITION = { Folder = "OfflineEarnings", Events = { "Offer" }, Functions = { "Claim" } }

function OfflineEarnings.Init(ctx: any): any
    local economy = ctx.get("Economy")
    local remotes = ctx.Remotes.server(DEFINITION)
    local offerEvent = remotes.Offer :: RemoteEvent
    local claimFunction = remotes.Claim :: RemoteFunction
    local claimed = Signal.new()
    local pending: { [Player]: number } = {}

    local function prepareFor(player: Player, lastSeenAt: number, rateMultiplier: number?, isVip: boolean?): number
        local result = Payout.calculate(ctx.Config, lastSeenAt, os.time(), rateMultiplier, isVip)
        if not result.Eligible then
            pending[player] = nil
            return 0
        end
        pending[player] = result.Coins
        offerEvent:FireClient(player, {
            Coins = result.Coins,
            ElapsedSeconds = result.ElapsedSeconds,
            Duration = Payout.formatDuration(result.ElapsedSeconds),
        })
        return result.Coins
    end

    local function claim(player: Player): (boolean, number)
        local coins = pending[player]
        if not coins then
            return false, 0
        end
        pending[player] = nil
        economy.add(player, coins, "offline_earnings")
        claimed:Fire(player, coins)
        return true, coins
    end

    claimFunction.OnServerInvoke = claim
    return { prepareFor = prepareFor, claim = claim, claimed = claimed, pending = pending }
end

function OfflineEarnings.Destroy(_ctx: any, api: any)
    table.clear(api.pending)
end

return OfflineEarnings
