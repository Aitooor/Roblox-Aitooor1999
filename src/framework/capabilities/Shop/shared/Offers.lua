--!strict
-- Pure upgrade catalogue: what a game can sell for its own coins, what each level
-- costs and what it is worth. No Roblox API and no state, so a broken price can
-- never reach a player.

local Offers = {}

export type Offer = {
    Id: string,
    Name: string,
    Effect: string,
    PerLevel: number,
    BaseCost: number,
    Growth: number,
    MaxLevel: number,
}

export type Catalog = { [string]: Offer }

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

local function whole(value: any, fallback: number, label: string, minimum: number): number
    if value == nil then
        return fallback
    end
    if type(value) ~= "number" or value ~= value or value % 1 ~= 0 or value < minimum then
        error(`{label} must be a whole number of at least {minimum}`, 3)
    end
    return value
end

local function positive(value: any, fallback: number, label: string): number
    if value == nil then
        return fallback
    end
    if type(value) ~= "number" or value ~= value or value <= 0 then
        error(`{label} must be a positive number`, 3)
    end
    return value
end

-- A growth below one would make each level cheaper and could round a price down to
-- nothing, so a price curve may only stay flat or rise.
local function growth(value: any, fallback: number, label: string): number
    local resolved = positive(value, fallback, label)
    if resolved < 1 then
        error(`{label} must be at least 1 (a price may not shrink)`, 3)
    end
    return resolved
end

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
        PerLevel = positive(configured.PerLevel, 2, `offer {id}: PerLevel`),
        BaseCost = whole(configured.BaseCost, 100, `offer {id}: BaseCost`, 1),
        Growth = growth(configured.Growth, 1.6, `offer {id}: Growth`),
        MaxLevel = whole(configured.MaxLevel, 5, `offer {id}: MaxLevel`, 1),
    }
end

function Offers.normalise(config: any): Catalog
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

-- The base price times the growth, once per level already owned, always whole.
function Offers.cost(offer: Offer, level: number): number
    local owned = whole(level, 0, "the level", 0)
    return math.floor(offer.BaseCost * offer.Growth ^ owned + 0.5)
end

function Offers.next(offer: Offer, level: number): { level: number, cost: number }?
    local owned = whole(level, 0, "the level", 0)
    if owned >= offer.MaxLevel then
        return nil
    end
    return { level = owned + 1, cost = Offers.cost(offer, owned) }
end

function Offers.effect(offer: Offer, level: number): number
    return offer.PerLevel * whole(level, 0, "the level", 0)
end

function Offers.levelKey(offer: Offer): string
    return `upgrade_{offer.Id}`
end

return Offers
