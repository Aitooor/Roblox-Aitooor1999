--!strict
-- Pure catalogue of what a game sells for Robux. Asset ids are data, never logic,
-- and a game with nothing to sell composes cleanly and simply sells nothing.

local CatalogEntry = require("./CatalogEntry")

local Catalog = {}

export type Pass = CatalogEntry.Pass
export type Product = CatalogEntry.Product
export type Catalog = CatalogEntry.Catalog

local function claimUnique(usedIds: { [string]: boolean }, usedAssets: { [number]: string }, id: string, asset: number)
    if usedIds[id] then
        error(`two catalogue entries share the id {id}`, 3)
    end
    usedIds[id] = true
    if usedAssets[asset] then
        error(`asset {asset} is used by both {usedAssets[asset]} and {id}`, 3)
    end
    usedAssets[asset] = id
end

local function normaliseList<T>(
    raw: any,
    label: string,
    parse: (any) -> T & { Id: string, AssetId: number },
    usedIds: { [string]: boolean },
    usedAssets: { [number]: string },
    target: { [string]: T }
)
    if raw == nil then
        return
    end
    if type(raw) ~= "table" then
        error(`Monetization.{label} must be a list`, 3)
    end
    for _, entry in ipairs(raw :: { any }) do
        local item = parse(entry)
        claimUnique(usedIds, usedAssets, item.Id, item.AssetId)
        target[item.Id] = item
    end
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

    normaliseList(configured.Passes, "Passes", CatalogEntry.parsePass, usedIds, usedAssets, catalog.Passes)
    normaliseList(configured.Products, "Products", CatalogEntry.parseProduct, usedIds, usedAssets, catalog.Products)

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
