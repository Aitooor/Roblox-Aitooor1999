--!strict
-- Catalog: pure lookup, bonus calculation, eligibility, and snapshot helpers for RobuxStore.

local CatalogNormalise = require("./CatalogNormalise")
local CatalogTypes = require("./CatalogTypes")

export type ProductKind = CatalogTypes.ProductKind
export type BadgeKind = CatalogTypes.BadgeKind
export type StoreItem = CatalogTypes.StoreItem
export type Catalog = CatalogTypes.Catalog
export type SnapshotRow = CatalogTypes.SnapshotRow

local Catalog = {}

function Catalog.normalise(config: any): Catalog
    return CatalogNormalise.normalise(config)
end

function Catalog.totalCoins(item: StoreItem): number
    if item.Coins <= 0 then
        return 0
    end
    return math.floor(item.Coins * (1 + item.BonusPercent / 100) + 0.5)
end

function Catalog.find(catalog: Catalog, id: string): StoreItem?
    return catalog.ById[id]
end

function Catalog.findByProductId(catalog: Catalog, productId: number): StoreItem?
    if productId <= 0 then
        return nil
    end
    return catalog.ByProductId[productId]
end

function Catalog.findByPassId(catalog: Catalog, passId: number): StoreItem?
    if passId <= 0 then
        return nil
    end
    return catalog.ByPassId[passId]
end

function Catalog.canPurchase(
    item: StoreItem,
    ownedPasses: { [string]: boolean }?,
    boughtOneTime: { [string]: boolean }?
): boolean
    if item.Kind == "pass" and ownedPasses and ownedPasses[item.Id] then
        return false
    end
    if item.OneTime and boughtOneTime and boughtOneTime[item.Id] then
        return false
    end
    return true
end

function Catalog.snapshot(
    catalog: Catalog,
    ownedPasses: { [string]: boolean }?,
    boughtOneTime: { [string]: boolean }?
): { SnapshotRow }
    local rows: { SnapshotRow } = {}
    for _, item in ipairs(catalog.Items) do
        local purchasable = Catalog.canPurchase(item, ownedPasses, boughtOneTime)
        table.insert(rows, {
            Id = item.Id,
            Title = item.Title,
            Kind = item.Kind,
            Robux = item.Robux,
            ProductId = item.ProductId,
            PassId = item.PassId,
            Coins = item.Coins,
            BonusPercent = item.BonusPercent,
            TotalCoins = Catalog.totalCoins(item),
            Badge = item.Badge,
            PerkKey = item.PerkKey,
            OneTime = item.OneTime,
            Owned = not purchasable,
            CanPurchase = purchasable,
        })
    end
    return rows
end

return Catalog
