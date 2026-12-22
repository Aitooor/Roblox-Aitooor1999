--!strict
local Assert = require("../../src/test/testkit/Assert")
local Packs = require("../../src/games/grow-brainrot-egg/shared/FallbackPacks")
local grant = require("../../src/games/grow-brainrot-egg/shared/FallbackGrant")

Assert.equal(Packs.quote(51, 0).amount, 500, "smallest sufficient pack")
Assert.equal(Packs.quote(50, 2).tier, 3, "completed purchases raise the tier")
Assert.equal(Packs.quote(50, 99).tier, 4, "price tier is capped")
Assert.equal(Packs.quote(9000000, 1).amount, 5000000, "large deficits can use multiple packs")
Assert.equal(Packs.quote(0, 0), nil, "no offer without a deficit")
Assert.equal(Packs.byProduct(0), nil, "unconfigured IDs are never accepted")
local seen: { [number]: boolean } = {}
for _, universe in { 10791950585, 10792505334 } do
    Assert.equal(#Packs.list(0, universe), 6, "six shop package options")
    local otherUniverse = if universe == 10791950585 then 10792505334 else 10791950585
    for _, amount in { 50, 500, 5000, 50000, 500000, 5000000 } do
        for tier = 1, 4 do
            local quote = Packs.quote(amount, tier - 1, universe)
            Assert.isTrue(quote.productId > 0 and not seen[quote.productId], "unique product")
            seen[quote.productId] = true
            Assert.equal(Packs.byProduct(quote.productId, universe).amount, amount, "receipt amount")
            Assert.equal(Packs.byProduct(quote.productId, otherUniverse), nil, "products are scoped to their universe")
        end
    end
end
local p: any = { ledger = { receipts = {} }, coins = 10, totalEarned = 10 }
Assert.isTrue(grant(p, "receipt", 50), "first delivery")
Assert.isTrue(not grant(p, "receipt", 50), "duplicate delivery")
Assert.equal(p.coins, 60, "coins granted once")
Assert.equal(p.fallbackUses, 1, "tier increased once")
print("Fallback pack tests passed")
