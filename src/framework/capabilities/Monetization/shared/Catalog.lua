--!strict
-- Pure catalogue of what a game sells for Robux. Asset ids are data, never logic,
-- and a game with nothing to sell composes cleanly and simply sells nothing.

local Catalog = {}

export type Pass = { Id: string, Name: string, AssetId: number, Effect: string?, Value: number? }
export type Product = { Id: string, Name: string, AssetId: number, Coins: number }
export type Catalog = { Passes: { [string]: Pass }, Products: { [string]: Product } }

local function assetId(value: any, label: string): number
    if type(value) ~= "number" or value ~= value or value % 1 ~= 0 or value <= 0 then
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

function Catalog.normalise(config: any): Catalog
    local configured = if type(config) == "table" then config.Monetization else nil
    if configured ~= nil and type(configured) ~= "table" then
        error("config.Monetization must be a table", 2)
    end
    configured = configured or {}

    local catalog: Catalog = { Passes = {}, Products = {} }
    local usedAssets: { [number]: string } = {}
    local usedIds: { [string]: boolean } = {}

    local function claimId(id: string)
        if usedIds[id] then
            error(`two catalogue entries share the id {id}`, 2)
        end
        usedIds[id] = true
    end

    local passes = configured.Passes
    if passes ~= nil then
        if type(passes) ~= "table" then
            error("Monetization.Passes must be a list", 2)
        end
        local passList = passes :: { any }
        for _, entry in ipairs(passList) do
            local id = idOf(entry)
            claimId(id)
            local asset = assetId(entry.AssetId, `pass {id}`)
            if usedAssets[asset] then
                error(`asset {asset} is used by both {usedAssets[asset]} and {id}`, 2)
            end
            usedAssets[asset] = id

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
            if effect ~= nil then
                if type(value) ~= "number" or value ~= value or value % 1 ~= 0 or value < 1 then
                    error(`pass {id}: Value must be a whole number of at least 1`, 2)
                end
            end

            catalog.Passes[id] = {
                Id = id,
                Name = nameOf(entry, id),
                AssetId = asset,
                Effect = effect,
                Value = value,
            }
        end
    end

    local products = configured.Products
    if products ~= nil then
        if type(products) ~= "table" then
            error("Monetization.Products must be a list", 2)
        end
        local productList = products :: { any }
        for _, entry in ipairs(productList) do
            local id = idOf(entry)
            claimId(id)
            local asset = assetId(entry.AssetId, `product {id}`)
            if usedAssets[asset] then
                error(`asset {asset} is used by both {usedAssets[asset]} and {id}`, 2)
            end
            usedAssets[asset] = id
            local coins = entry.Coins
            if coins == nil then
                coins = 0
            elseif type(coins) ~= "number" or coins ~= coins or coins % 1 ~= 0 or coins < 0 then
                error(`product {id}: Coins must be a whole, non-negative number`, 2)
            end
            catalog.Products[id] = { Id = id, Name = nameOf(entry, id), AssetId = asset, Coins = coins }
        end
    end

    return catalog
end

function Catalog.passByAsset(catalog: Catalog, assetId_: number): Pass?
    for _, pass in pairs(catalog.Passes) do
        if pass.AssetId == assetId_ then
            return pass
        end
    end
    return nil
end

function Catalog.productByAsset(catalog: Catalog, assetId_: number): Product?
    for _, product in pairs(catalog.Products) do
        if product.AssetId == assetId_ then
            return product
        end
    end
    return nil
end

return Catalog
