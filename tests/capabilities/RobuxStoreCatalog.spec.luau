--!strict
-- Run headless: luau tests/capabilities/RobuxStoreCatalog.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Catalog = require("../../src/framework/capabilities/RobuxStore/shared/Catalog")

-- 1. Default catalog is plug-and-play and includes starter, bundle, pass, boost.
local defaults = Catalog.normalise(nil)
Assert.isTrue(#defaults.Items >= 4, "default catalog has items")
Assert.isTrue(Catalog.find(defaults, "starter_pack") ~= nil, "default catalog includes starter_pack")
Assert.isTrue(Catalog.find(defaults, "vip_pass") ~= nil, "default catalog includes vip_pass")
Assert.isTrue(Catalog.find(defaults, "coins_chest") ~= nil, "default catalog includes coins_chest")
Assert.isTrue(Catalog.find(defaults, "luck_boost") ~= nil, "default catalog includes luck_boost")
Assert.equal(Catalog.findByProductId(defaults, 0), nil, "ProductId 0 is not indexed")
Assert.equal(Catalog.findByPassId(defaults, 0), nil, "PassId 0 is not indexed")

-- 2. Bonus coin calculation.
local chest = Catalog.find(defaults, "coins_chest")
Assert.isTrue(chest ~= nil, "coins_chest exists")
if chest then
    Assert.equal(Catalog.totalCoins(chest), 1200, "1000 coins + 20% bonus = 1200")
end
local vault = Catalog.find(defaults, "coins_vault")
if vault then
    Assert.equal(Catalog.totalCoins(vault), 3500, "2500 coins + 40% bonus = 3500")
end
local vip = Catalog.find(defaults, "vip_pass")
if vip then
    Assert.equal(Catalog.totalCoins(vip), 0, "pass with 0 coins totals 0")
end

-- 3. Custom manifest catalog, ProductId/PassId lookup, and ownership locks.
local custom = Catalog.normalise({
    RobuxStore = {
        Items = {
            {
                Id = "starter",
                Title = "Starter Bundle",
                Kind = "starter",
                Robux = 99,
                ProductId = 1001,
                Coins = 500,
                BonusPercent = 10,
                Badge = "LIMITED",
                PerkKey = "starter_perk",
            },
            {
                Id = "vip",
                Title = "VIP",
                Kind = "pass",
                Robux = 299,
                PassId = 2001,
                Badge = "POPULAR",
                PerkKey = "vip",
            },
            {
                Id = "revive",
                Title = "Revive",
                Kind = "boost",
                Robux = 15,
                ProductId = 1002,
            },
        },
    },
})

local byProd = Catalog.findByProductId(custom, 1001)
Assert.isTrue(byProd ~= nil and byProd.Id == "starter", "findByProductId finds starter")
Assert.equal(Catalog.findByProductId(custom, 9999), nil, "unknown ProductId returns nil")

local byPass = Catalog.findByPassId(custom, 2001)
Assert.isTrue(byPass ~= nil and byPass.Id == "vip", "findByPassId finds vip")
Assert.equal(Catalog.findByPassId(custom, 1001), nil, "ProductId does not match PassId")

local starterItem = Catalog.find(custom, "starter") :: Catalog.StoreItem
local vipItem = Catalog.find(custom, "vip") :: Catalog.StoreItem
local reviveItem = Catalog.find(custom, "revive") :: Catalog.StoreItem

-- One-time starter pack lock.
Assert.isTrue(Catalog.canPurchase(starterItem, {}, {}), "starter purchasable initially")
Assert.isTrue(not Catalog.canPurchase(starterItem, {}, { starter = true }), "starter locked after one-time purchase")

-- Gamepass ownership lock.
Assert.isTrue(Catalog.canPurchase(vipItem, {}, {}), "vip purchasable initially")
Assert.isTrue(not Catalog.canPurchase(vipItem, { vip = true }, {}), "vip locked when pass owned")

-- Repeatable boost stays purchasable.
Assert.isTrue(Catalog.canPurchase(reviveItem, { vip = true }, { starter = true }), "boost remains purchasable")

-- 4. Snapshot formatting.
local snap = Catalog.snapshot(custom, { vip = true }, { starter = true })
Assert.equal(#snap, 3, "snapshot has 3 rows")
Assert.equal(snap[1].Id, "starter", "row 1 is starter")
Assert.equal(snap[1].TotalCoins, 550, "starter totalCoins is 550")
Assert.isTrue(snap[1].Owned and not snap[1].CanPurchase, "starter is Owned and not CanPurchase")
Assert.equal(snap[2].Id, "vip", "row 2 is vip")
Assert.isTrue(snap[2].Owned and not snap[2].CanPurchase, "vip is Owned and not CanPurchase")
Assert.equal(snap[3].Id, "revive", "row 3 is revive")
Assert.isTrue(not snap[3].Owned and snap[3].CanPurchase, "revive is not Owned and CanPurchase")

-- 5. Invalid config rejections.
local function rejects(cfg: any): boolean
    local ok = pcall(function()
        Catalog.normalise(cfg)
    end)
    return not ok
end

Assert.isTrue(rejects({ RobuxStore = { Items = { { Id = "bad", Kind = "invalid" } } } }), "rejects invalid Kind")
Assert.isTrue(
    rejects({ RobuxStore = { Items = { { Id = "bad", Kind = "bundle", Robux = -5 } } } }),
    "rejects negative Robux"
)
Assert.isTrue(
    rejects({
        RobuxStore = {
            Items = {
                { Id = "dup", Kind = "bundle", ProductId = 1 },
                { Id = "dup", Kind = "bundle", ProductId = 2 },
            },
        },
    }),
    "rejects duplicate Id"
)

print("RobuxStoreCatalog tests passed")
