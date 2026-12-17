--!strict
-- Run headless: luau tests/capabilities/MinigamesRotation.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Rotation = require("../../src/framework/capabilities/Minigames/shared/Rotation")

local modes = Rotation.DEFAULT_MODES
Assert.equal(#modes, 3, "default rotation defines 3 minigame modes")
Assert.equal(modes[1].Id, "CoinFrenzy", "first default mode is CoinFrenzy")
Assert.equal(modes[2].Id, "ZoneControl", "second default mode is ZoneControl")
Assert.equal(modes[3].Id, "SpeedTrial", "third default mode is SpeedTrial")

-- pickMode wraps around deterministically.
local m1 = Rotation.pickMode(modes, 1)
Assert.isTrue(m1 ~= nil, "pickMode(1) returns a mode")
if m1 then
    Assert.equal(m1.Id, "CoinFrenzy", "index 1 picks CoinFrenzy")
end

local m4 = Rotation.pickMode(modes, 4)
Assert.isTrue(m4 ~= nil, "pickMode(4) wraps around")
if m4 then
    Assert.equal(m4.Id, "CoinFrenzy", "index 4 wraps to CoinFrenzy")
end

local m3 = Rotation.pickMode(modes, 3)
if m3 then
    Assert.equal(m3.Id, "SpeedTrial", "index 3 picks SpeedTrial")
end

Assert.isTrue(Rotation.pickMode({}, 1) == nil, "pickMode on empty list returns nil")

-- formatBanner formats title and remaining seconds.
local title, sub = Rotation.formatBanner(m1, 44.2)
Assert.equal(title, "Coin Frenzy", "formatBanner returns mode Title")
Assert.equal(sub, "Collect bonus coins around the arena! (45s)", "formatBanner ceils remaining seconds")

local nilTitle, nilSub = Rotation.formatBanner(nil, 10)
Assert.equal(nilTitle, "Intermission", "nil mode formats Intermission title")
Assert.equal(nilSub, "Waiting for next minigame", "nil mode formats waiting subtitle")

-- resolve filters invalid entries and preserves valid custom modes.
local custom = Rotation.resolve({
    Minigames = {
        Modes = {
            { Id = "Tag", Title = "Freeze Tag", Subtitle = "Avoid the tagger!", Duration = 30, Reward = 40 },
            { Id = "Bad", Title = "Zero", Duration = 0 },
        },
    },
})
Assert.equal(#custom, 1, "resolve filters non-positive duration")
Assert.equal(custom[1].Id, "Tag", "resolve keeps valid mode")

print("Minigames/Rotation tests passed")
