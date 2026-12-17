--!strict
-- Run headless: luau tests/capabilities/ZonesGates.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Gates = require("../../src/framework/capabilities/Zones/shared/Gates")

local defaults = Gates.normalise(nil)
Assert.equal(#defaults, 2, "default zones config has two gates")
local meadow = Gates.find(defaults, "meadow_gate")
Assert.notNil(meadow, "includes meadow_gate")
Assert.equal(Gates.unlockKey(meadow :: Gates.Gate), "zone_unlocked_meadow_gate", "unlock key is stable")

local okPoor, reasonPoor = Gates.canUnlock(meadow :: Gates.Gate, false, 50)
Assert.equal(okPoor, false, "cannot unlock gate without enough coins")
Assert.equal(reasonPoor, "not enough coins", "insufficient coins reports reason")

local okUnlock, reasonUnlock = Gates.canUnlock(meadow :: Gates.Gate, false, 100)
Assert.isTrue(okUnlock, "can unlock gate with exact cost")
Assert.equal(reasonUnlock, nil, "valid unlock has no refusal reason")

local okDup, reasonDup = Gates.canUnlock(meadow :: Gates.Gate, true, 999)
Assert.equal(okDup, false, "cannot unlock already unlocked gate")
Assert.equal(reasonDup, "already unlocked", "already unlocked reports reason")

local custom = Gates.normalise({
    Zones = {
        Gates = {
            { Id = "sky", Name = "Sky Island", Cost = 500, Position = { 10, 8, -30 }, Size = { 20, 12, 2 } },
        },
    },
})
Assert.equal(#custom, 1, "custom gates override defaults")
Assert.equal(custom[1].Cost, 500, "custom cost is preserved")

local function rejects(value: any): boolean
    local ok = pcall(function()
        Gates.normalise(value)
    end)
    return not ok
end

Assert.isTrue(rejects({ Zones = { Gates = { { Id = "bad", Cost = -10 } } } }), "rejects negative cost")
Assert.isTrue(rejects({ Zones = { Gates = { { Id = "bad", Size = { 0, 10, 2 } } } } }), "rejects zero size")
Assert.isTrue(rejects({ Zones = { Gates = { { Id = "a" }, { Id = "a" } } } }), "rejects duplicate gate ids")

print("Zones/Gates tests passed")
