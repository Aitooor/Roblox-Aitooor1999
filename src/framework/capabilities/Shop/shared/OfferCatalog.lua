--!strict
-- Normalises and validates a game's configured shop offer catalogue.

local OfferTypes = require("./OfferTypes")
local OfferValidation = require("./OfferValidation")

export type Offer = OfferTypes.Offer
export type Catalog = OfferTypes.Catalog

local OfferCatalog = {}

local RESERVED = "coins"

local DEFAULTS: { Offer } = {
    {
        Id = "Speed",
        Name = "Speed",
        Effect = "Speed",
        PerLevel = 2,
        BaseCost = 150,
        Growth = 1.6,
        MaxLevel = 5,
    },
    {
        Id = "Magnet",
        Name = "Magnet",
        Effect = "Magnet",
        PerLevel = 4,
        BaseCost = 200,
        Growth = 1.7,
        MaxLevel = 5,
    },
}

local function build(configured: any): Offer
    if type(configured) ~= "table" then
        error("an offer must be a table", 3)
    end
    local id = configured.Id
    if type(id) ~= "string" or id == "" then
        error("an offer needs an id", 3)
    end
    if id == RESERVED then
        error(`an offer may not be called "{RESERVED}"`, 3)
    end
    local name = configured.Name
    if name ~= nil and type(name) ~= "string" then
        error(`offer {id}: Name must be a string`, 3)
    end
    local effect = configured.Effect
    if effect ~= nil and type(effect) ~= "string" then
        error(`offer {id}: Effect must be a string`, 3)
    end
    return {
        Id = id,
        Name = if type(name) == "string" then name else id,
        Effect = if type(effect) == "string" then effect else id,
        PerLevel = OfferValidation.positive(configured.PerLevel, 2, `offer {id}: PerLevel`),
        BaseCost = OfferValidation.whole(configured.BaseCost, 100, `offer {id}: BaseCost`, 1),
        Growth = OfferValidation.growth(configured.Growth, 1.6, `offer {id}: Growth`),
        MaxLevel = OfferValidation.whole(configured.MaxLevel, 5, `offer {id}: MaxLevel`, 1),
    }
end

function OfferCatalog.normalise(config: any): Catalog
    local configured = if type(config) == "table" then config.Shop else nil
    if configured ~= nil and type(configured) ~= "table" then
        error("config.Shop must be a table", 2)
    end
    configured = configured or {}

    local list = configured.Offers
    if list == nil then
        list = DEFAULTS
    elseif type(list) ~= "table" then
        error("Shop.Offers must be a list", 2)
    end

    local catalog: Catalog = {}
    for _, entry in ipairs(list) do
        local offer = build(entry)
        if catalog[offer.Id] ~= nil then
            error(`two offers share the id {offer.Id}`, 2)
        end
        catalog[offer.Id] = offer
    end
    return catalog
end

return OfferCatalog
