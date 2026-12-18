--!strict
-- Run headless: luau tests/capabilities/LuckMeterSpec.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Luck = require("../../src/framework/capabilities/LuckMeter/shared/Luck")

-- 1. Config normalisation defaults and overrides
local defaultCfg = Luck.normalise(nil)
Assert.equal(defaultCfg.BaseLuck, 1, "default BaseLuck is 1")
Assert.equal(defaultCfg.MaxMultiplier, 25, "default MaxMultiplier is 25")
Assert.equal(defaultCfg.DefaultSurgeLabel, "SUPER LUCK!", "default surge label")

local customCfg = Luck.normalise({
    LuckMeter = {
        BaseLuck = 1.5,
        MaxMultiplier = 10,
        DefaultSurgeLabel = "MEGA LUCK!",
    },
})
Assert.equal(customCfg.BaseLuck, 1.5, "custom BaseLuck")
Assert.equal(customCfg.MaxMultiplier, 10, "custom MaxMultiplier")
Assert.equal(customCfg.DefaultSurgeLabel, "MEGA LUCK!", "custom DefaultSurgeLabel")

-- 2. Source stacking (base, aura, boost, vip, party)
local state = Luck.createState()
Assert.equal(Luck.total(state, nil, 0), 1, "empty state returns base luck 1")

Luck.setSource(state, "aura", 0.5)
Luck.setSource(state, "vip", 0.25)
Luck.setSource(state, "party", 0.25)
Luck.setSource(state, "boost", 1.5, 60)
Assert.equal(Luck.total(state, nil, 10), 3.5, "sources stack additively on top of BaseLuck")

-- Updating or clearing a source
Luck.setSource(state, "party", 0)
Assert.equal(Luck.total(state, nil, 10), 3.25, "setting bonus <= 0 removes source")

-- 3. Expiration pruning via tick() and now checks
Assert.equal(Luck.total(state, nil, 60), 1.75, "expired boost is ignored at expiresAt")
local _, changedAt59 = Luck.tick(state, 59)
Assert.isTrue(not changedAt59, "tick before expiry reports no change")
Assert.isTrue(state.sources.boost ~= nil, "boost still present at t=59")

local _, changedAt60 = Luck.tick(state, 60)
Assert.isTrue(changedAt60, "tick at expiry reports changed")
Assert.isTrue(state.sources.boost == nil, "expired boost is pruned from state")
Assert.isTrue(state.sources.aura ~= nil, "permanent aura source remains")

-- 4. Server surge multiplier & expiry
Luck.setSurge(state, 3, 120, "x3 SURGE!")
Assert.equal(Luck.total(state, nil, 70), 1.75 * 3, "surge multiplies personal luck")

local _, surgeTickBefore = Luck.tick(state, 119)
Assert.isTrue(not surgeTickBefore, "surge remains active before expiry")
local _, surgeTickAt = Luck.tick(state, 120)
Assert.isTrue(surgeTickAt, "surge is pruned at expiry")
Assert.isTrue(state.surge == nil, "state.surge is nil after expiry")
Assert.equal(Luck.total(state, nil, 120), 1.75, "total reverts to personal luck after surge expires")

-- 5. MaxMultiplier clamp
local highState = Luck.createState()
Luck.setSource(highState, "aura", 5)
Luck.setSource(highState, "boost", 4, 100)
Luck.setSurge(highState, 5, 100, "x5 SUPER LUCK!")
-- Personal = 1 + 5 + 4 = 10; * 5 = 50 -> clamped to default MaxMultiplier 25
Assert.equal(Luck.total(highState, nil, 10), 25, "total clamps to default MaxMultiplier 25")
Assert.equal(Luck.total(highState, customCfg, 10), 10, "total clamps to custom MaxMultiplier 10")

-- 6. Snapshot builder
local snap = Luck.snapshot(highState, nil, 25)
Assert.equal(snap.Total, 25, "snapshot Total is clamped")
Assert.equal(snap.Personal, 10, "snapshot Personal reflects unclamped personal sum")
Assert.isTrue(snap.SurgeActive, "snapshot SurgeActive is true")
Assert.equal(snap.SurgeMultiplier, 5, "snapshot SurgeMultiplier is 5")
Assert.equal(snap.SurgeRemaining, 75, "snapshot SurgeRemaining is 75")
Assert.equal(snap.SurgeLabel, "x5 SUPER LUCK!", "snapshot SurgeLabel matches")
Assert.equal(snap.Sources.aura.Bonus, 5, "snapshot includes permanent aura")
Assert.isTrue(snap.Sources.aura.Remaining == nil, "permanent source has nil Remaining")
Assert.equal(snap.Sources.boost.Remaining, 75, "timed source reports Remaining")

-- Snapshot with expired surge
local expiredSnap = Luck.snapshot(highState, nil, 100)
Assert.isTrue(not expiredSnap.SurgeActive, "expired surge is inactive in snapshot")
Assert.equal(expiredSnap.SurgeMultiplier, 1, "expired surge multiplier resets to 1")
Assert.equal(expiredSnap.SurgeRemaining, 0, "expired surge remaining is 0")
Assert.equal(expiredSnap.Total, 6, "only permanent aura (1 + 5) remains at t=100")

print("LuckMeter tests passed")
