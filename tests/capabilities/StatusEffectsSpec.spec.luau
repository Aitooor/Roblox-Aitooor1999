--!strict
-- Run headless: luau tests/capabilities/StatusEffectsSpec.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Effects = require("../../src/framework/capabilities/StatusEffects/shared/Effects")

local function near(actual: number, expected: number, eps: number, label: string)
    Assert.isTrue(math.abs(actual - expected) <= eps, `{label}: expected ~{expected}, got {actual}`)
end

local config = Effects.normalise({
    Effects = {
        rage = {
            Title = "Rage",
            Kind = "buff",
            Duration = 5,
            MaxStacks = 3,
            Stats = { Damage = 1.2 },
        },
    },
})

-- Built-in presets exist.
for _, id in ipairs({ "speed", "frenzy", "shield", "luck", "burn", "freeze", "poison", "rage" }) do
    Assert.notNil(config.Effects[id], `preset {id} exists`)
end

local s0 = Effects.createState()
Assert.equal(#Effects.active(s0, 100), 0, "initial state has no active effects")
Assert.equal(Effects.has(s0, "speed", 100), false, "has() is false on empty state")
Assert.equal(Effects.multiplier(s0, config, "MoveSpeed", 100), 1, "base multiplier is 1")

-- Apply speed (+35% move speed) at t=100; input s0 is not mutated.
local s1 = Effects.apply(s0, config, "speed", 100)
Assert.equal(Effects.has(s0, "speed", 100), false, "apply does not mutate input state")
Assert.isTrue(Effects.has(s1, "speed", 100), "speed is active at t=100")
near(Effects.multiplier(s1, config, "MoveSpeed", 102), 1.35, 1e-4, "speed gives 1.35 MoveSpeed")
Assert.equal(Effects.has(s1, "speed", 108), false, "speed expires at boundary t=108")
Assert.equal(Effects.multiplier(s1, config, "MoveSpeed", 108), 1, "expired speed returns multiplier 1")

-- Unknown effect is a no-op.
local sUnknown = Effects.apply(s1, config, "nonexistent", 101)
Assert.equal(sUnknown, s1, "unknown effectId returns same state")

-- Frenzy (+50% attack speed, +25% damage) + Shield + Luck.
local s2 = Effects.apply(s1, config, "frenzy", 101)
s2 = Effects.apply(s2, config, "shield", 101)
s2 = Effects.apply(s2, config, "luck", 101)
near(Effects.multiplier(s2, config, "AttackSpeed", 102), 1.5, 1e-4, "frenzy AttackSpeed 1.5")
near(Effects.multiplier(s2, config, "Damage", 102), 1.25, 1e-4, "frenzy Damage 1.25")
near(Effects.multiplier(s2, config, "DamageTaken", 102), 0.5, 1e-4, "shield DamageTaken 0.5")
near(Effects.multiplier(s2, config, "Luck", 102), 1.5, 1e-4, "luck Luck 1.5")

-- Freeze (-40% move speed) combines multiplicatively with Speed (1.35 * 0.6 = 0.81).
local s3 = Effects.apply(s2, config, "freeze", 102)
near(Effects.multiplier(s3, config, "MoveSpeed", 103), 1.35 * 0.6, 1e-4, "speed * freeze = 0.81")

-- Refreshing speed extends its expiration and keeps stacks at 1.
local s4 = Effects.apply(s3, config, "speed", 105, 10)
Assert.equal(s4.speed.Stacks, 1, "speed stays at max 1 stack")
Assert.equal(s4.speed.ExpiresAt, 115, "refreshing speed updates ExpiresAt")

-- Remove works cleanly without mutating input.
local sRemoved = Effects.remove(s4, "freeze")
Assert.isTrue(Effects.has(s4, "freeze", 105), "remove does not mutate input")
Assert.equal(Effects.has(sRemoved, "freeze", 105), false, "freeze removed")

-- Poison stacking & DoT ticks.
local p0 = Effects.createState()
local p1 = Effects.apply(p0, config, "poison", 10, 6, 2)
local p2 = Effects.apply(p1, config, "poison", 10.5, 6, 2)
Assert.equal(p2.poison.Stacks, 4, "poison stacks 2 + 2 = 4")
local pMax = Effects.apply(p2, config, "poison", 10.8, 6, 10)
Assert.equal(pMax.poison.Stacks, 5, "poison caps at MaxStacks=5")

-- Tick at t=12.5 should fire 2 DoT ticks (at t=11 and t=12) of 5 * 3 = 15 damage each.
local pTicked, expired1, ticks1 = Effects.tick(pMax, config, 12.5)
Assert.equal(#expired1, 0, "poison not expired at t=12.5")
Assert.equal(#ticks1, 2, "2 poison ticks fired by t=12.5")
Assert.equal(ticks1[1].Damage, 15, "5-stack poison deals 15 damage per tick")
Assert.equal(ticks1[2].Damage, 15, "second poison tick also deals 15 damage")

-- Tick past expiry (t=17) fires remaining ticks up to ExpiresAt (16.8) and prunes poison.
local pDone, expired2, ticks2 = Effects.tick(pTicked, config, 17)
Assert.equal(#expired2, 1, "poison expired by t=17")
Assert.equal(expired2[1], "poison", "expired list contains poison")
Assert.equal(#ticks2, 4, "4 remaining poison ticks (t=13,14,15,16) fired before expiry")
Assert.equal(Effects.has(pDone, "poison", 17), false, "poison pruned from state")

-- Custom stackable stat buff (rage: +20% damage per stack, max 3).
local r1 = Effects.apply(Effects.createState(), config, "rage", 20, nil, 3)
near(Effects.multiplier(r1, config, "Damage", 21), 1.6, 1e-4, "3-stack rage gives 1.6x Damage")

-- Snapshot reports remaining time.
local snap = Effects.snapshot(r1, config, 22)
Assert.equal(#snap, 1, "snapshot has 1 entry")
Assert.equal(snap[1].Id, "rage", "snapshot entry id is rage")
Assert.equal(snap[1].Stacks, 3, "snapshot entry stacks is 3")
Assert.equal(snap[1].Remaining, 3, "snapshot remaining is 3s")

print("StatusEffects tests passed")
