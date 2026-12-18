--!strict
-- Pure pricing, progression, effect, and persistence-key calculations for offers.

local OfferTypes = require("./OfferTypes")
local OfferValidation = require("./OfferValidation")

export type Offer = OfferTypes.Offer

local OfferPricing = {}

-- The base price times the growth, once per level already owned, always whole.
function OfferPricing.cost(offer: Offer, level: number): number
    local owned = OfferValidation.whole(level, 0, "the level", 0)
    return math.floor(offer.BaseCost * offer.Growth ^ owned + 0.5)
end

function OfferPricing.next(offer: Offer, level: number): { level: number, cost: number }?
    local owned = OfferValidation.whole(level, 0, "the level", 0)
    if owned >= offer.MaxLevel then
        return nil
    end
    return { level = owned + 1, cost = OfferPricing.cost(offer, owned) }
end

function OfferPricing.effect(offer: Offer, level: number): number
    return offer.PerLevel * OfferValidation.whole(level, 0, "the level", 0)
end

function OfferPricing.levelKey(offer: Offer): string
    return `upgrade_{offer.Id}`
end

return OfferPricing
