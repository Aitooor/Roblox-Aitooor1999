--!strict
-- Shop (server): a purchase is validated here and nowhere else. The client may ask,
-- but only this decides whether a player can afford an upgrade.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Offers = require(ReplicatedStorage.Framework.Capabilities.Shop.Offers)
local Checkout = require(ReplicatedStorage.Framework.Capabilities.Shop.Checkout)
local Signal = require(ReplicatedStorage.Framework.Core.Signal)

local Shop = { Id = "Shop" }

function Shop.Init(ctx: any): any
    local persistence = ctx.get("Persistence")
    local economy = ctx.get("Economy")
    local catalog = Offers.normalise(ctx.Config)
    local purchased = Signal.new()

    local function levelOf(player: Player, offer: Offers.Offer): number
        return persistence.get(player).stats[Offers.levelKey(offer)] or 0
    end

    return {
        offers = catalog,
        purchased = purchased,
        level = function(player: Player, id: string): number
            local offer = catalog[id]
            if not offer then
                return 0
            end
            return levelOf(player, offer)
        end,
        next = function(player: Player, id: string): { level: number, cost: number }?
            local offer = catalog[id]
            if not offer then
                return nil
            end
            return Offers.next(offer, levelOf(player, offer))
        end,
        purchase = function(player: Player, id: string): (boolean, string?)
            local offer = catalog[id]
            if not offer then
                return false, "unknown offer"
            end

            local decision = Checkout.decide(offer, levelOf(player, offer), economy.get(player), Offers.next)
            if not decision.ok then
                return false, decision.reason
            end

            -- Server order: take the coins first, then record the level, so a
            -- failure on the second step can never hand out a free upgrade.
            economy.add(player, -decision.cost, `shop_{offer.Id}`)
            persistence.setCounter(player, Offers.levelKey(offer), decision.nextLevel)
            purchased:fire(player, offer.Id, decision.nextLevel)
            return true, nil
        end,
    }
end

return Shop
