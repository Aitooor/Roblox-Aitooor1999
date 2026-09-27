--!strict
-- Run headless: luau tests/capabilities/PersistenceSchema.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Schema = require("../../src/framework/capabilities/Persistence/shared/Schema")

local empty = Schema.empty()
Assert.equal(empty.schemaVersion, Schema.VERSION, "a new profile is at the current version")
Assert.equal(empty.coins, 0, "a new profile starts empty")
Assert.equal(#Schema.migrate(nil).stats, 0, "nil loads as a fresh profile")

-- A legacy v1 profile (the shape Orb Rush shipped) is upgraded, keeping its values
-- and moving the orb total into the counters where it belongs.
local legacy = { coins = 120, orbs = 7 }
local upgraded = Schema.migrate(legacy)
Assert.equal(upgraded.schemaVersion, Schema.VERSION, "a legacy profile is upgraded")
Assert.equal(upgraded.coins, 120, "a legacy balance survives")
Assert.equal(upgraded.stats.orbs, 7, "a legacy orb total becomes the orbs counter")

-- A current profile round-trips untouched.
local current = Schema.migrate({ schemaVersion = Schema.VERSION, coins = 5, stats = { orbs = 2, deaths = 3 } })
Assert.equal(current.stats.deaths, 3, "counters survive")
Assert.equal(current.stats.orbs, 2, "and so does the orb counter")

-- Garbage fields never corrupt a profile.
local dirty = Schema.migrate({ coins = "lots", orbs = -4, stats = "nope" })
Assert.equal(dirty.coins, 0, "a non-numeric balance falls back to zero")
Assert.equal(dirty.stats.orbs, 0, "a negative legacy total is clamped to zero")
Assert.equal(#dirty.stats, 0, "a non-table stats block falls back to empty")

-- A counter may never be called "coins": the balance has its own field.
Assert.equal(Schema.withCoins(empty, 10).coins, 10, "the balance can be set")
Assert.equal(empty.coins, 0, "and the input is not mutated")

local function rejectsCoins(value: any): boolean
    local ok = pcall(function()
        Schema.withCoins(Schema.empty(), value)
    end)
    return not ok
end

Assert.isTrue(rejectsCoins(-1), "a negative balance is rejected")
Assert.isTrue(rejectsCoins(1.5), "a fractional balance is rejected")
Assert.isTrue(rejectsCoins(0 / 0), "a nan balance is rejected")
Assert.isTrue(rejectsCoins("5"), "a non-number balance is rejected")

local counted = Schema.withCounter(empty, "orbs", 3)
Assert.equal(counted.stats.orbs, 3, "a counter can be set")
Assert.equal(empty.stats.orbs, nil, "and the input is not mutated")

local function rejectsCounter(name: any, value: any): boolean
    local ok = pcall(function()
        Schema.withCounter(Schema.empty(), name, value)
    end)
    return not ok
end

Assert.isTrue(rejectsCounter("coins", 5), "a counter called coins is rejected")
Assert.isTrue(rejectsCounter("orbs", -1), "a negative counter is rejected")
Assert.isTrue(rejectsCounter("orbs", 1.5), "a fractional counter is rejected")
Assert.isTrue(rejectsCounter("", 1), "a counter needs a name")

-- Rewards are recorded once and idempotently.
local once = Schema.markReward(empty, "milestone_1")
local twice = Schema.markReward(once, "milestone_1")
Assert.isTrue(Schema.hasReward(twice, "milestone_1"), "marking twice still records the reward")
local rewardCount = 0
for _ in pairs(twice.rewards) do
    rewardCount += 1
end
Assert.equal(rewardCount, 1, "marking twice keeps one entry")

print("Persistence/Schema tests passed")
