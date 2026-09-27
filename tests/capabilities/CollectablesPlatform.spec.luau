--!strict
-- Run headless: luau tests/capabilities/CollectablesPlatform.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Plan = require("../../src/framework/capabilities/Collectables/shared/Plan")
local Util = require("../../src/framework/core/Util")

local HELPERS: Plan.Helpers = { hash = Util.hash, rng = Util.rng }
local SPEC = { PerPlatform = { 2, 4 }, RareChance = 0.25, CommonValue = 1, RareValue = 5 }

local platform = { X = 100, Y = 40, Z = -200, Radius = 20, Height = 6 }

-- The same platform always yields the same orbs, so a re-entered chunk is the same world.
local first = Plan.forPlatform(SPEC, 20260927, 3, platform, HELPERS)
local again = Plan.forPlatform(SPEC, 20260927, 3, platform, HELPERS)
Assert.equal(#first, #again, "the count is stable")
for index, orb in ipairs(first) do
    Assert.equal(orb.OffsetX, again[index].OffsetX, `orb {index} x is stable`)
    Assert.equal(orb.Rare, again[index].Rare, `orb {index} rarity is stable`)
end

-- A different platform differs, and the count respects the spec.
Assert.isTrue(#first >= SPEC.PerPlatform[1] and #first <= SPEC.PerPlatform[2], "the count respects the spec")
local other = Plan.forPlatform(SPEC, 20260927, 4, platform, HELPERS)
Assert.isTrue(#first ~= #other or first[1].OffsetX ~= other[1].OffsetX, "a different index differs")

-- Every orb stays on its platform, above the top face, so nothing floats unreachable.
for index, orb in ipairs(first) do
    local distance = math.sqrt(orb.OffsetX * orb.OffsetX + orb.OffsetZ * orb.OffsetZ)
    Assert.isTrue(distance <= platform.Radius * 0.75, `orb {index} is within the platform`)
    Assert.isTrue(orb.OffsetY > platform.Height / 2, `orb {index} floats above the platform`)
    if orb.Rare then
        Assert.equal(orb.Value, SPEC.RareValue, `rare orb {index} is worth the rare value`)
    else
        Assert.equal(orb.Value, SPEC.CommonValue, `common orb {index} is worth the common value`)
    end
end

-- A platform with a zero radius is refused rather than producing impossible offsets.
local function rejects(value: any): boolean
    local ok = pcall(function()
        Plan.forPlatform(SPEC, 1, 1, value, HELPERS)
    end)
    return not ok
end

Assert.isTrue(rejects({ X = 0, Y = 0, Z = 0, Radius = 0, Height = 4 }), "a zero radius is refused")
Assert.isTrue(rejects(nil), "a missing platform is refused")

print("Collectables/Platform tests passed")
