--!strict
-- Run headless: luau tests/capabilities/RunLoopSummary.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Summary = require("../../src/framework/capabilities/RunLoop/shared/Summary")

local fallback = Summary.normalise(nil)
Assert.equal(fallback.wave, 1, "nil input defaults wave to 1")
Assert.equal(fallback.kills, 0, "nil input defaults kills to 0")
Assert.equal(fallback.coins, 0, "nil input defaults coins to 0")
Assert.equal(fallback.durationSeconds, 0, "nil input defaults duration to 0")

local clamped = Summary.normalise({
    wave = 0,
    kills = -4,
    coins = 42.9,
    durationSeconds = -10,
})
Assert.equal(clamped.wave, 1, "wave clamps to minimum 1")
Assert.equal(clamped.kills, 0, "negative kills clamp to 0")
Assert.equal(clamped.coins, 42, "coins floor to integer")
Assert.equal(clamped.durationSeconds, 0, "negative duration clamps to 0")

Assert.equal(Summary.formatDuration(0), "0:00", "zero seconds")
Assert.equal(Summary.formatDuration(65), "1:05", "pads seconds below 10")
Assert.equal(Summary.formatDuration(125.9), "2:05", "floors fractional seconds")

local formatted = Summary.format({
    wave = 5,
    kills = 27,
    coins = 180,
    durationSeconds = 94,
})
Assert.equal(formatted.title, "RUN ENDED", "summary title")
Assert.equal(formatted.waveLine, "Wave Reached: 5", "wave line")
Assert.equal(formatted.killsLine, "Enemies Defeated: 27", "kills line")
Assert.equal(formatted.coinsLine, "Coins Earned: 180", "coins line")
Assert.equal(formatted.durationLine, "Time Survived: 1:34", "duration line")

print("RunLoop/Summary tests passed")
