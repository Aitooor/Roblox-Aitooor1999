--!strict
-- Run headless: luau tests/capabilities/MonetizationCatalog.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Catalog = require("../../src/framework/capabilities/Monetization/shared/Catalog")

-- A game with nothing to sell still composes cleanly.
local empty = Catalog.normalise(nil)
Assert.equal(empty.Passes.Vip, nil, "there is no default game pass")
Assert.equal(empty.Products.Coins100, nil, "and no default product")

local catalog = Catalog.normalise({
    Monetization = {
        Passes = { { Id = "Vip", Name = "VIP", AssetId = 111 } },
        Products = { { Id = "Coins100", Name = "100 coins", AssetId = 222, Coins = 100 } },
    },
})
Assert.equal(catalog.Passes.Vip.AssetId, 111, "a pass keeps its asset id")
Assert.equal(catalog.Products.Coins100.Coins, 100, "a product knows what it grants")
Assert.equal(Catalog.passByAsset(catalog, 111).Id, "Vip", "a pass is found by asset id")
Assert.equal(Catalog.productByAsset(catalog, 222).Id, "Coins100", "a product is found by asset id")
Assert.equal(Catalog.productByAsset(catalog, 999), nil, "an unknown asset id matches nothing")
Assert.equal(Catalog.passByAsset(catalog, 222), nil, "an asset id does not leak across kinds")

-- A product with no coins is still a valid product (a cosmetic).
local cosmetic = Catalog.normalise({ Monetization = { Products = { { Id = "Skin", AssetId = 333 } } } })
Assert.equal(cosmetic.Products.Skin.Coins, 0, "a cosmetic grants no coins by default")

local function rejects(value: any): boolean
    local ok = pcall(function()
        Catalog.normalise(value)
    end)
    return not ok
end

Assert.isTrue(
    rejects({ Monetization = { Products = { { Id = "A", AssetId = 1, Coins = -1 } } } }),
    "a negative grant is refused"
)
Assert.isTrue(
    rejects({ Monetization = { Products = { { Id = "A", AssetId = 0, Coins = 1 } } } }),
    "a zero asset id is refused"
)
Assert.isTrue(
    rejects({
        Monetization = {
            Passes = { { Id = "A", AssetId = 5 } },
            Products = { { Id = "B", AssetId = 5, Coins = 1 } },
        },
    }),
    "two things cannot share an asset id"
)
Assert.isTrue(
    rejects({
        Monetization = { Products = { { Id = "A", AssetId = 1, Coins = 1 }, { Id = "A", AssetId = 2, Coins = 2 } } },
    }),
    "two products cannot share an id"
)
Assert.isTrue(
    rejects({ Monetization = { Passes = { { Id = "A", AssetId = 1 }, { Id = "A", AssetId = 2 } } } }),
    "two passes cannot share an id"
)

-- A pass can carry a passive effect; a broken one is refused.
local withEffect = Catalog.normalise({
    Monetization = {
        Passes = { { Id = "Double", AssetId = 111, Effect = "Coins", Value = 2 } },
    },
})
Assert.equal(withEffect.Passes.Double.Effect, "Coins", "a pass keeps its effect")
Assert.equal(withEffect.Passes.Double.Value, 2, "and its value")
Assert.equal(catalog.Passes.Vip.Effect, nil, "a pass without an effect has none")

Assert.isTrue(
    rejects({ Monetization = { Passes = { { Id = "Bad", AssetId = 1, Effect = "Coins", Value = 0 } } } }),
    "an effect must be worth at least one"
)
Assert.isTrue(
    rejects({ Monetization = { Passes = { { Id = "Bad", AssetId = 1, Effect = "Coins", Value = -2 } } } }),
    "a negative effect is refused"
)
Assert.isTrue(
    rejects({ Monetization = { Passes = { { Id = "Bad", AssetId = 1, Value = 2 } } } }),
    "a value without an effect is refused"
)

print("Monetization/Catalog tests passed")
