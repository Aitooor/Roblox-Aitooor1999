--!strict
-- Run headless: luau tests/capabilities/ResourceMeterVitals.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Vitals = require("../../src/framework/capabilities/ResourceMeter/shared/Vitals")

local defaults = Vitals.defaults()
Assert.equal(#defaults, 2, "defaults include Stamina and Shield")
Assert.equal(defaults[1].Id, "Stamina", "first default meter is Stamina")
Assert.equal(defaults[2].Id, "Shield", "second default meter is Shield")

local resolvedDefault = Vitals.resolve(nil)
Assert.equal(#resolvedDefault, 2, "nil config resolves to defaults")

local customMeters = Vitals.resolve({
    ResourceMeter = {
        Meters = {
            {
                Id = "Hunger",
                Title = "HUNGER",
                Max = 100,
                Start = 80,
                DrainPerSecond = 2,
                RegenPerSecond = 0,
                Color = { 240, 170, 70 },
            },
            {
                Id = "Nitro",
                Title = "NITRO",
                Max = 50,
                Start = 10,
                DrainPerSecond = 0,
                RegenPerSecond = 5,
                Color = { 80, 200, 255 },
            },
        },
    },
})
Assert.equal(#customMeters, 2, "custom meters resolve")
Assert.equal(customMeters[1].Id, "Hunger", "custom first meter is Hunger")
Assert.equal(customMeters[2].Id, "Nitro", "custom second meter is Nitro")

local state = Vitals.newState(customMeters)
Assert.equal(state.Hunger, 80, "Hunger starts at configured Start")
Assert.equal(state.Nitro, 10, "Nitro starts at configured Start")

local stepped = Vitals.step(state, customMeters, 3)
Assert.equal(state.Hunger, 80, "step does not mutate original state")
Assert.equal(stepped.Hunger, 74, "Hunger drains by 2/s over 3s")
Assert.equal(stepped.Nitro, 25, "Nitro regens by 5/s over 3s")

local clampedZero = Vitals.step(stepped, customMeters, 100)
Assert.equal(clampedZero.Hunger, 0, "drain clamps at 0")
Assert.equal(clampedZero.Nitro, 50, "regen clamps at Max")

local refilled = Vitals.refill(clampedZero, customMeters, "Hunger", 45)
Assert.equal(clampedZero.Hunger, 0, "refill does not mutate original state")
Assert.equal(refilled.Hunger, 45, "refill adds amount")

local overfilled = Vitals.refill(refilled, customMeters, "Hunger", 200)
Assert.equal(overfilled.Hunger, 100, "refill clamps at Max")

local drained = Vitals.refill(overfilled, customMeters, "Hunger", -150)
Assert.equal(drained.Hunger, 0, "negative refill clamps at 0")

local unchanged = Vitals.refill(refilled, customMeters, "Unknown", 50)
Assert.equal(unchanged.Hunger, 45, "unknown meter id leaves state intact")

Assert.isTrue(math.abs(Vitals.ratio(refilled, customMeters, "Hunger") - 0.45) < 0.0001, "ratio computes fraction")
Assert.equal(Vitals.ratio(refilled, customMeters, "Missing"), 0, "unknown meter ratio is 0")

print("ResourceMeter/Vitals tests passed")
