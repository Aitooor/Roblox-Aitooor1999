--!strict
-- Economy (server): the coin balance, kept in the player's profile so it survives a
-- session. Every change goes through the pure ledger, so the balance cannot be
-- driven negative by a caller.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Ledger = require(ReplicatedStorage.Framework.Capabilities.Economy.Ledger)
local Signal = require(ReplicatedStorage.Framework.Core.Signal)

local Economy = { Id = "Economy" }

function Economy.Init(ctx: any): any
    local persistence = ctx.get("Persistence")
    local changed = Signal.new()

    -- Monetization is optional and looked up lazily: a game that sells nothing still
    -- has an economy, and a player who owns no pass simply has a multiplier of one.
    local function multiplierFor(player: Player): number
        local monetization = ctx.get("Monetization")
        if not monetization or type(monetization.effectValue) ~= "function" then
            return 1
        end
        return monetization.effectValue(player, "Coins") or 1
    end

    return {
        changed = changed,
        get = function(player: Player): number
            return persistence.get(player).coins
        end,
        add = function(player: Player, amount: number, reason: string?): number
            local balance = Ledger.apply(persistence.get(player).coins, amount, multiplierFor(player))
            persistence.setCoins(player, balance)
            changed:fire(player, balance, amount, reason)
            return balance
        end,
    }
end

return Economy
