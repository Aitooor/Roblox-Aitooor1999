--!strict
-- Run headless: luau tests/capabilities/CombatHitbox.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Hitbox = require("../../src/framework/capabilities/Combat/shared/Hitbox")

local defaults = Hitbox.resolve(nil)
Assert.equal(defaults.Damage, 25, "default Damage is 25")
Assert.equal(defaults.Range, 9, "default Range is 9")
Assert.equal(defaults.ArcDegrees, 120, "default ArcDegrees is 120")
Assert.equal(defaults.Cooldown, 0.45, "default Cooldown is 0.45")
Assert.equal(defaults.PvpEnabled, false, "default PvpEnabled is false")

local custom = Hitbox.resolve({
    Combat = {
        Damage = 40,
        Range = 12,
        ArcDegrees = 180,
        Cooldown = 0.3,
        Knockback = 50,
        KnockbackLift = 10,
        PvpEnabled = true,
    },
})
Assert.equal(custom.Damage, 40, "custom Damage applied")
Assert.equal(custom.Range, 12, "custom Range applied")
Assert.equal(custom.ArcDegrees, 180, "custom ArcDegrees applied")
Assert.equal(custom.PvpEnabled, true, "custom PvpEnabled applied")

-- Cooldown checks
Assert.isTrue(Hitbox.canSwing(nil, 10, 0.5), "first swing is always allowed")
Assert.isTrue(not Hitbox.canSwing(10, 10.2, 0.5), "swing blocked before cooldown elapses")
Assert.isTrue(Hitbox.canSwing(10, 10.5, 0.5), "swing allowed exactly at cooldown boundary")

-- Arc & range checks (facing -Z)
local origin = { X = 0, Y = 0, Z = 0 }
local forward = { X = 0, Y = 0, Z = -1 }

Assert.isTrue(Hitbox.inArc(origin, forward, { X = 0, Y = 0, Z = -5 }, 9, 120), "target directly ahead in arc")
Assert.isTrue(Hitbox.inArc(origin, forward, { X = 3, Y = 0, Z = -4 }, 9, 120), "target within 120 deg cone")
Assert.isTrue(not Hitbox.inArc(origin, forward, { X = 0, Y = 0, Z = 5 }, 9, 120), "target behind is outside arc")
Assert.isTrue(not Hitbox.inArc(origin, forward, { X = 0, Y = 0, Z = -12 }, 9, 120), "target out of range")
Assert.isTrue(Hitbox.inArc(origin, forward, { X = 0, Y = 0, Z = 5 }, 9, 360), "360 arc hits behind")
Assert.isTrue(Hitbox.inArc(origin, forward, { X = 0, Y = 0, Z = 0 }, 9, 120), "zero-distance target hits")

-- Knockback vector checks
local kb = Hitbox.knockbackVector(origin, { X = 3, Y = 0, Z = 4 }, 50, 12)
Assert.isTrue(math.abs(kb.X - 30) < 0.001, "knockback X normalized * force")
Assert.isTrue(math.abs(kb.Z - 40) < 0.001, "knockback Z normalized * force")
Assert.equal(kb.Y, 12, "knockback Y uses lift")

local kbZero = Hitbox.knockbackVector(origin, origin, 40, 8)
Assert.equal(kbZero.X, 0, "coincident knockback X is 0")
Assert.equal(kbZero.Y, 8, "coincident knockback Y is lift")
Assert.equal(kbZero.Z, -40, "coincident knockback falls back to -Z")

print("Combat/Hitbox tests passed")
