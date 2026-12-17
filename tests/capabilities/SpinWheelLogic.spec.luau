--!strict
-- Run headless: luau tests/capabilities/SpinWheelLogic.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Wheel = require("../../src/framework/capabilities/SpinWheel/shared/Wheel")

local SLICES: { Wheel.Slice } = {
    { Id = "a", Title = "+10 Coins", Coins = 10, Weight = 50 },
    { Id = "b", Title = "+50 Coins", Coins = 50, Weight = 30 },
    { Id = "c", Title = "+100 Coins", Coins = 100, Weight = 20 },
}

-- pick is deterministic for given roll01 values.
Assert.equal(Wheel.pick(SLICES, 0).Id, "a", "roll 0 picks first slice")
Assert.equal(Wheel.pick(SLICES, 0.49).Id, "a", "roll 0.49 stays in first slice")
Assert.equal(Wheel.pick(SLICES, 0.51).Id, "b", "roll 0.51 picks second slice")
Assert.equal(Wheel.pick(SLICES, 0.85).Id, "c", "roll 0.85 picks third slice")
Assert.equal(Wheel.pick(SLICES, 1).Id, "c", "roll 1 picks last slice")

-- DefaultSlices is non-empty and valid.
Assert.isTrue(#Wheel.DefaultSlices >= 3, "default slices populated")
local pickedDefault = Wheel.pick(Wheel.DefaultSlices, 0.5)
Assert.isTrue(pickedDefault.Coins > 0, "default slice awards coins")

-- pick rejects empty slices or out-of-range roll01.
local function rejectsPick(slices: any, roll: any): boolean
    local ok = pcall(function()
        Wheel.pick(slices, roll)
    end)
    return not ok
end

Assert.isTrue(rejectsPick({}, 0.5), "empty slices rejected")
Assert.isTrue(rejectsPick(SLICES, -0.1), "negative roll01 rejected")
Assert.isTrue(rejectsPick(SLICES, 1.1), "roll01 > 1 rejected")

-- canSpin checks cooldown accurately.
local okFirst, remFirst = Wheel.canSpin(nil, 1000, 60)
Assert.isTrue(okFirst, "never spun can spin")
Assert.equal(remFirst, 0, "zero remaining when ready")

local okWait, remWait = Wheel.canSpin(1000, 1015, 60)
Assert.isTrue(not okWait, "cannot spin during cooldown")
Assert.equal(remWait, 45, "remaining seconds computed")

local okExact, remExact = Wheel.canSpin(1000, 1060, 60)
Assert.isTrue(okExact, "can spin at exact cooldown boundary")
Assert.equal(remExact, 0, "zero remaining at boundary")

local okPast, remPast = Wheel.canSpin(1000, 1200, 60)
Assert.isTrue(okPast, "can spin after cooldown")
Assert.equal(remPast, 0, "zero remaining after cooldown")

print("SpinWheel/Wheel tests passed")
