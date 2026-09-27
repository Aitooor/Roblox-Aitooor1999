--!strict
-- Run headless: luau tests/capabilities/MonetizationReceipts.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Receipts = require("../../src/framework/capabilities/Monetization/shared/Receipts")
local Schema = require("../../src/framework/capabilities/Persistence/shared/Schema")

local product = { Id = "Coins100", Name = "100 coins", AssetId = 222, Coins = 100 }

-- A fresh receipt grants once.
local first = Receipts.resolve(product, "purchase-1", Schema.empty())
Assert.isTrue(first.grant, "a fresh receipt grants")
Assert.equal(first.coins, 100, "and pays the product's coins")
Assert.equal(first.key, "receipt_purchase-1", "with a stable key to record")

-- The same receipt delivered again grants nothing, and is not an error.
local profile = Schema.empty()
profile.rewards[first.key] = true
local second = Receipts.resolve(product, "purchase-1", profile)
Assert.isTrue(not second.grant, "a replayed receipt does not pay twice")
Assert.equal(second.coins, 0, "and pays nothing")

-- A different purchase of the same product is a new grant.
Assert.isTrue(Receipts.resolve(product, "purchase-2", profile).grant, "another purchase is new")

-- A product that grants nothing still records its receipt, so it is never replayed.
local cosmetic = { Id = "Skin", Name = "Skin", AssetId = 333, Coins = 0 }
local cosmeticReceipt = Receipts.resolve(cosmetic, "purchase-3", Schema.empty())
Assert.isTrue(cosmeticReceipt.grant, "a cosmetic purchase is still a grant")
Assert.equal(cosmeticReceipt.coins, 0, "that pays no coins")

local function rejects(purchaseId: any): boolean
    local ok = pcall(function()
        Receipts.resolve(product, purchaseId, Schema.empty())
    end)
    return not ok
end

Assert.isTrue(rejects(""), "an empty purchase id is refused")
Assert.isTrue(rejects(nil), "a missing purchase id is refused")

print("Monetization/Receipts tests passed")
