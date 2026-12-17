--!strict
-- Run headless: luau tests/capabilities/CodesRegistry.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Registry = require("../../src/framework/capabilities/Codes/shared/Registry")

-- Normalisation trims whitespace and folds case.
Assert.equal(Registry.normalize("  welcome  "), "WELCOME", "trims and uppercases")
Assert.equal(Registry.normalize("LaUnCh"), "LAUNCH", "folds mixed case")
Assert.equal(Registry.normalize("   "), "", "blank string normalises to empty")
Assert.equal(Registry.normalize(123), "", "non-string normalises to empty")

-- Default entries resolve cleanly when no config is provided.
local defaults = Registry.normalise(nil)
Assert.equal(#defaults, 2, "two default promo codes")

-- Custom configuration is normalised and looked up case-insensitively.
local entries = Registry.normalise({
    Codes = {
        { Code = "  starter ", Coins = 75, Label = "Starter gift" },
        { Code = "vip", Coins = 250 },
    },
})
Assert.equal(#entries, 2, "two configured codes")

local found = Registry.lookup(entries, "STARTER")
Assert.isTrue(found ~= nil, "lookup matches normalised code")
Assert.equal((found :: Registry.CodeEntry).Coins, 75, "returns configured coin reward")
Assert.equal((found :: Registry.CodeEntry).Label, "Starter gift", "preserves custom label")

local fallbackLabel = Registry.lookup(entries, "  ViP\t")
Assert.isTrue(fallbackLabel ~= nil, "lookup handles tabs and mixed case")
Assert.equal((fallbackLabel :: Registry.CodeEntry).Label, "VIP", "defaults label to normalised code")
Assert.equal((fallbackLabel :: Registry.CodeEntry).Coins, 250, "returns vip coin reward")

-- Single-use check and error reasons.
local ok1, err1, entry1 = Registry.canRedeem(entries, "starter", {})
Assert.isTrue(ok1, "fresh code can be redeemed")
Assert.equal(err1, nil, "no error on valid redeem")
Assert.equal((entry1 :: Registry.CodeEntry).Coins, 75, "returns entry with reward")

local ok2, err2 = Registry.canRedeem(entries, "STARTER", { STARTER = true })
Assert.isTrue(not ok2, "redeemed code cannot be used twice")
Assert.equal(err2, "already redeemed", "reports already redeemed")

local ok3, err3 = Registry.canRedeem(entries, "nope", {})
Assert.isTrue(not ok3, "unknown code is rejected")
Assert.equal(err3, "invalid code", "reports invalid code")

local ok4, err4 = Registry.canRedeem(entries, "   ", {})
Assert.isTrue(not ok4, "empty code is rejected")
Assert.equal(err4, "enter a code", "reports empty code")

-- Snapshot marks redeemed vs redeemable entries deterministically.
local snap = Registry.snapshot(entries, { STARTER = true })
Assert.equal(#snap, 2, "snapshot lists all codes")
Assert.isTrue(snap[1].Redeemed and not snap[1].Redeemable, "first entry is marked redeemed")
Assert.isTrue(not snap[2].Redeemed and snap[2].Redeemable, "second entry remains redeemable")

-- Reward key is normalised for Persistence.
Assert.equal(Registry.rewardKey("  starter "), "code_STARTER", "reward key is canonical")

-- Invalid configurations are rejected.
local function rejects(config: any): boolean
    local ok = pcall(function()
        Registry.normalise(config)
    end)
    return not ok
end

Assert.isTrue(rejects({ Codes = { { Code = "", Coins = 10 } } }), "empty code rejected")
Assert.isTrue(rejects({ Codes = { { Code = "A", Coins = -5 } } }), "negative coins rejected")
Assert.isTrue(
    rejects({ Codes = { { Code = "dup", Coins = 10 }, { Code = "DUP", Coins = 20 } } }),
    "duplicate code rejected"
)

print("Codes/Registry tests passed")
