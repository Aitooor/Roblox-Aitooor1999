--!strict
-- Entry parsing and validation for Monetization catalogue passes and products.

local CatalogEntry = {}

export type Pass = { Id: string, Name: string, AssetId: number, Effect: string?, Value: number? }
export type Product = { Id: string, Name: string, AssetId: number, Coins: number }
export type Catalog = { Passes: { [string]: Pass }, Products: { [string]: Product } }

local function isWholeNumber(value: any): boolean
    return type(value) == "number" and value == value and value % 1 == 0
end

local function assetId(value: any, label: string): number
    if not isWholeNumber(value) or value <= 0 then
        error(`{label} needs a positive whole AssetId`, 3)
    end
    return value
end

local function nameOf(entry: any, id: string): string
    if entry.Name == nil then
        return id
    end
    if type(entry.Name) ~= "string" or entry.Name == "" then
        error(`{id}: Name must be a non-empty string`, 3)
    end
    return entry.Name
end

local function idOf(entry: any): string
    if type(entry) ~= "table" then
        error("a catalogue entry must be a table", 3)
    end
    if type(entry.Id) ~= "string" or entry.Id == "" then
        error("a catalogue entry needs an id", 3)
    end
    return entry.Id
end

function CatalogEntry.parsePass(entry: any): Pass
    local id = idOf(entry)
    local asset = assetId(entry.AssetId, `pass {id}`)

    -- A pass may carry a passive effect (e.g. Coins x2). A value without an
    -- effect, or an effect worth nothing, would sell a pass that gives nothing.
    local effect = entry.Effect
    if effect ~= nil and (type(effect) ~= "string" or effect == "") then
        error(`pass {id}: Effect must be a non-empty string`, 2)
    end
    local value = entry.Value
    if effect == nil and value ~= nil then
        error(`pass {id}: Value needs an Effect`, 2)
    end
    if effect ~= nil and (not isWholeNumber(value) or value < 1) then
        error(`pass {id}: Value must be a whole number of at least 1`, 2)
    end

    return {
        Id = id,
        Name = nameOf(entry, id),
        AssetId = asset,
        Effect = effect,
        Value = value,
    }
end

function CatalogEntry.parseProduct(entry: any): Product
    local id = idOf(entry)
    local asset = assetId(entry.AssetId, `product {id}`)
    local coins = entry.Coins
    if coins == nil then
        coins = 0
    elseif not isWholeNumber(coins) or coins < 0 then
        error(`product {id}: Coins must be a whole, non-negative number`, 2)
    end

    return {
        Id = id,
        Name = nameOf(entry, id),
        AssetId = asset,
        Coins = coins,
    }
end

return CatalogEntry
