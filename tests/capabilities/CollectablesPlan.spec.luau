--!strict
-- Run headless: luau tests/capabilities/CollectablesPlan.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Plan = require("../../src/framework/capabilities/Collectables/shared/Plan")
local Chunks = require("../../src/framework/capabilities/Worldgen/shared/Chunks")
local Util = require("../../src/framework/core/Util")

local HELPERS: Plan.Helpers = { hash = Util.hash, rng = Util.rng, key = Chunks.key }
local SPEC = { Count = 40, MapRadius = 130, Height = 3.5, RareChance = 0.15, CommonValue = 1, RareValue = 5 }

-- The same seed always lays out the same collectables.
local first = Plan.generate(SPEC, 20260927, HELPERS)
local again = Plan.generate(SPEC, 20260927, HELPERS)
Assert.equal(#first, SPEC.Count, "the spec decides how many collectables")
Assert.equal(first[1].X, again[1].X, "positions are reproducible")
Assert.equal(first[1].Rare, again[1].Rare, "rarity is reproducible")

local other = Plan.generate(SPEC, 1, HELPERS)
Assert.isTrue(other[1].X ~= first[1].X, "a different seed moves them")

-- Every collectable is inside the map, at the configured height, and carries the
-- value its rarity means.
local rares = 0
for index, item in ipairs(first) do
    local distance = math.sqrt(item.X * item.X + item.Z * item.Z)
    Assert.isTrue(distance <= SPEC.MapRadius - 12, `item {index} is inside the map`)
    Assert.equal(item.Y, SPEC.Height, `item {index} sits at the configured height`)
    if item.Rare then
        rares += 1
        Assert.equal(item.Value, SPEC.RareValue, `rare item {index} is worth the rare value`)
    else
        Assert.equal(item.Value, SPEC.CommonValue, `common item {index} is worth the common value`)
    end
end
Assert.isTrue(rares > 0, "some are rare")
Assert.isTrue(rares < SPEC.Count, "and some are not")

-- The rare chance is honoured at its extremes.
for _, item in ipairs(Plan.generate({ Count = 5, RareChance = 0 }, 3, HELPERS)) do
    Assert.isTrue(not item.Rare, "a zero rare chance makes none rare")
end
for _, item in ipairs(Plan.generate({ Count = 5, RareChance = 1 }, 3, HELPERS)) do
    Assert.isTrue(item.Rare, "a full rare chance makes every one rare")
end

local function rejects(value: any): boolean
    local ok = pcall(function()
        Plan.generate(value, 1, HELPERS)
    end)
    return not ok
end

Assert.isTrue(rejects({ Count = 0 }), "a zero count is rejected")
Assert.isTrue(rejects({ RareChance = 2 }), "a chance above one is rejected")
Assert.isTrue(rejects({ CommonValue = -1 }), "a negative value is rejected")

print("Collectables/Plan tests passed")
