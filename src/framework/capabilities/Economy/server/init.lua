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

    -- Every multiplier the game composed: a Robux pass and a rebirth are different rewards for
    -- different efforts, so they multiply instead of replacing each other. Both are optional.
    local function multiplierFor(player: Player): number
        local total = 1

        -- deferred: read when a grant happens, long after every Init.
        local monetization = ctx.get("Monetization")
        if monetization and type(monetization.effectValue) == "function" then
            total *= monetization.effectValue(player, "Coins") or 1
        end

        -- deferred: same reason as above.
        local rebirth = ctx.get("Rebirth")
        if rebirth and type(rebirth.multiplier) == "function" then
            total *= rebirth.multiplier(player) or 1
        end

        return total
    end

    return {
        changed = changed,
        get = function(player: Player): number
            return persistence.get(player).coins
        end,
        add = function(player: Player, amount: number, reason: string?): number
            local before = persistence.get(player).coins
            local balance = Ledger.apply(before, amount, multiplierFor(player))
            persistence.setCoins(player, balance)
            -- The change actually applied, not the one that was asked for: a pass
            -- multiplier makes the two differ, and a listener must see what happened.
            changed:fire(player, balance, balance - before, reason)
            return balance
        end,
    }
end

return Economy
