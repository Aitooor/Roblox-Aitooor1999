--!strict
-- Pure upgrade catalogue: what a game can sell for its own coins, what each level
-- costs and what it is worth. No Roblox API and no state, so a broken price can
-- never reach a player.

local OfferCatalog = require("./OfferCatalog")
local OfferPricing = require("./OfferPricing")
local OfferTypes = require("./OfferTypes")

local Offers = {}

export type Offer = OfferTypes.Offer
export type Catalog = OfferTypes.Catalog

Offers.normalise = OfferCatalog.normalise
Offers.cost = OfferPricing.cost
Offers.next = OfferPricing.next
Offers.effect = OfferPricing.effect
Offers.levelKey = OfferPricing.levelKey

return Offers
