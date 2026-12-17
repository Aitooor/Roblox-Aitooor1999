--!strict
-- Codes (server): validates promo code redemptions via RemoteFunction, persists
-- redeemed codes via Persistence, and grants coin rewards via Economy.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Registry = require(ReplicatedStorage.Framework.Capability.Codes.Registry)
local Signal = require(ReplicatedStorage.Framework.Core.Signal)

local Codes = { Id = "Codes" }
local DEFINITION = { Folder = "Codes", Events = { "State" }, Functions = { "Redeem" } }

function Codes.Init(ctx: any): any
    local persistence = ctx.get("Persistence")
    local economy = ctx.get("Economy")
    local entries = Registry.normalise(ctx.Config)
    local redeemed = Signal.new()

    local remotes = ctx.Remotes.server(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local redeemFunction = remotes.Redeem :: RemoteFunction

    local sent: { [Player]: string } = {}

    local function redeemedMapFor(player: Player): { [string]: boolean }
        local map: { [string]: boolean } = {}
        for _, entry in ipairs(entries) do
            if persistence.hasReward(player, Registry.rewardKey(entry.Code)) then
                map[entry.Code] = true
            end
        end
        return map
    end

    local function buildPayload(player: Player): (string, { [string]: any })
        local rows = Registry.snapshot(entries, redeemedMapFor(player))
        local parts: { string } = {}
        for _, row in ipairs(rows) do
            table.insert(parts, `{row.Code}={tostring(row.Redeemed)}`)
        end
        return table.concat(parts, ","), { Codes = rows }
    end

    local function push(player: Player)
        local signature, payload = buildPayload(player)
        if sent[player] == signature then
            return
        end
        sent[player] = signature
        stateEvent:FireClient(player, payload)
    end

    persistence.loaded:connect(function(player: Player)
        push(player)
    end)

    Players.PlayerRemoving:Connect(function(player: Player)
        sent[player] = nil
    end)

    local function redeem(player: Player, rawCode: any): (boolean, string?, number)
        local ok, reason, entry = Registry.canRedeem(entries, rawCode, redeemedMapFor(player))
        if not ok or not entry then
            return false, reason, 0
        end

        -- Mark the code redeemed first so a concurrent invoke can never pay twice.
        persistence.markReward(player, Registry.rewardKey(entry.Code))
        if entry.Coins > 0 then
            economy.add(player, entry.Coins, `code_{entry.Code}`)
        end
        redeemed:fire(player, entry.Code, entry.Coins)
        push(player)
        return true, nil, entry.Coins
    end

    redeemFunction.OnServerInvoke = function(player: Player, rawCode: any): (boolean, string?, number)
        return redeem(player, rawCode)
    end

    return {
        entries = entries,
        redeemed = redeemed,
        redeem = redeem,
        push = push,
    }
end

return Codes
