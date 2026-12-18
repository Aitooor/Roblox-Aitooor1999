--!strict
-- Shop purchase handler (server): validates and executes upgrade purchases.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Offers = require(ReplicatedStorage.Framework.Capability.Shop.Offers)
local Checkout = require(ReplicatedStorage.Framework.Capability.Shop.Checkout)

local Purchase = {}

export type Dependencies = {
    catalog: { [string]: Offers.Offer },
    persistence: any,
    economy: any,
    purchased: any,
    push: (player: Player) -> (),
    levelOf: (player: Player, offer: Offers.Offer) -> number,
}

function Purchase.create(deps: Dependencies): (player: Player, id: string) -> (boolean, string?)
    local catalog = deps.catalog
    local persistence = deps.persistence
    local economy = deps.economy
    local purchased = deps.purchased
    local push = deps.push
    local levelOf = deps.levelOf

    return function(player: Player, id: string): (boolean, string?)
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
        push(player)
        return true, nil
    end
end

return Purchase
