--!strict
-- Run headless: luau tests/capabilities/PersistenceSchema.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Schema = require("../../src/framework/capabilities/Persistence/shared/Schema")

local empty = Schema.empty()
Assert.equal(empty.schemaVersion, Schema.VERSION, "a new profile is at the current version")
Assert.equal(empty.coins, 0, "a new profile starts empty")
Assert.equal(#Schema.migrate(nil).stats, 0, "nil loads as a fresh profile")

-- A legacy v1 profile (the shape Orb Rush shipped) is upgraded, keeping its values.
local legacy = { coins = 120, orbs = 7 }
local upgraded = Schema.migrate(legacy)
Assert.equal(upgraded.schemaVersion, Schema.VERSION, "a legacy profile is upgraded")
Assert.equal(upgraded.coins, 120, "a legacy balance survives")
Assert.equal(upgraded.orbs, 7, "a legacy orb count survives")

-- A current profile round-trips untouched.
local current = Schema.migrate({ schemaVersion = Schema.VERSION, coins = 5, orbs = 2, stats = { deaths = 3 } })
Assert.equal(current.stats.deaths, 3, "stats survive")

-- Garbage fields never corrupt a profile.
local dirty = Schema.migrate({ schemaVersion = Schema.VERSION, coins = "lots", orbs = -4, stats = "nope" })
Assert.equal(dirty.coins, 0, "a non-numeric balance falls back to zero")
Assert.equal(dirty.orbs, 0, "a negative counter falls back to zero")
Assert.equal(#dirty.stats, 0, "a non-table stats block falls back to empty")

-- Patching validates: only whole, non-negative numbers.
local patched = Schema.patch(empty, { coins = 10, orbs = 1 })
Assert.equal(patched.coins, 10, "a patch applies")
Assert.equal(empty.coins, 0, "patching does not mutate the input")

local function rejects(patch: any): boolean
    local ok = pcall(function()
        Schema.patch(Schema.empty(), patch)
    end)
    return not ok
end

Assert.isTrue(rejects({ coins = -1 }), "a negative amount is rejected")
Assert.isTrue(rejects({ coins = 1.5 }), "a fractional amount is rejected")
Assert.isTrue(rejects({ coins = 0 / 0 }), "a nan amount is rejected")
Assert.isTrue(rejects({ coins = "5" }), "a non-number amount is rejected")

-- Rewards are recorded once and idempotently.
local marked = Schema.markReward(empty, "first_orbs")
Assert.isTrue(Schema.hasReward(marked, "first_orbs"), "a reward is recorded")
Assert.isTrue(not Schema.hasReward(Schema.markReward(marked, "first_orbs"), "second"), "only the named one")
local once = Schema.markReward(empty, "first_orbs")
local twice = Schema.markReward(once, "first_orbs")
Assert.isTrue(Schema.hasReward(twice, "first_orbs"), "marking twice still records the reward")
local rewardCount = 0
for _ in pairs(twice.rewards) do
    rewardCount += 1
end
Assert.equal(rewardCount, 1, "marking twice keeps one entry")

print("Persistence/Schema tests passed")
