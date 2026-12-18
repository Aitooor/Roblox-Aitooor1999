--!strict
-- CatalogTypes: shared type definitions for RobuxStore products, passes, and snapshots.

export type ProductKind = "bundle" | "pass" | "starter" | "boost"
export type BadgeKind = "BEST VALUE" | "LIMITED" | "POPULAR" | ""

export type StoreItem = {
    Id: string,
    Title: string,
    Kind: ProductKind,
    Robux: number,
    ProductId: number,
    PassId: number,
    Coins: number,
    BonusPercent: number,
    Badge: BadgeKind,
    PerkKey: string,
    OneTime: boolean,
}

export type Catalog = {
    Items: { StoreItem },
    ById: { [string]: StoreItem },
    ByProductId: { [number]: StoreItem },
    ByPassId: { [number]: StoreItem },
}

export type SnapshotRow = {
    Id: string,
    Title: string,
    Kind: ProductKind,
    Robux: number,
    ProductId: number,
    PassId: number,
    Coins: number,
    BonusPercent: number,
    TotalCoins: number,
    Badge: BadgeKind,
    PerkKey: string,
    OneTime: boolean,
    Owned: boolean,
    CanPurchase: boolean,
}

return {}
