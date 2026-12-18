--!strict
-- CatalogDefaults: plug-and-play RobuxStore catalog used when no manifest items are supplied.

local CatalogTypes = require("./CatalogTypes")

local function item(
    id: string,
    title: string,
    kind: CatalogTypes.ProductKind,
    robux: number,
    coins: number,
    bonus: number,
    badge: CatalogTypes.BadgeKind,
    perk: string,
    oneTime: boolean
): CatalogTypes.StoreItem
    return {
        Id = id,
        Title = title,
        Kind = kind,
        Robux = robux,
        ProductId = 0,
        PassId = 0,
        Coins = coins,
        BonusPercent = bonus,
        Badge = badge,
        PerkKey = perk,
        OneTime = oneTime,
    }
end

local CatalogDefaults = {}

CatalogDefaults.ITEMS = {
    item("starter_pack", "Starter Pack", "starter", 99, 500, 0, "LIMITED", "starter_pack", true),
    item("coins_pouch", "Coin Pouch", "bundle", 49, 250, 0, "", "", false),
    item("coins_chest", "Treasure Chest", "bundle", 199, 1000, 20, "POPULAR", "", false),
    item("coins_vault", "Mega Vault", "bundle", 499, 2500, 40, "BEST VALUE", "", false),
    item("vip_pass", "VIP Pass", "pass", 299, 0, 0, "POPULAR", "vip", true),
    item("double_coins_pass", "2x Coins Pass", "pass", 399, 0, 0, "BEST VALUE", "double_coins", true),
    item("luck_boost", "Luck Boost", "boost", 25, 0, 0, "", "luck_boost", false),
} :: { CatalogTypes.StoreItem }

return CatalogDefaults
