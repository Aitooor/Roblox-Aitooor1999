--!strict
-- Run headless: luau tests/capabilities/EmotesWheel.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Catalog = require("../../src/framework/capabilities/Emotes/shared/Catalog")
local Keyframes = require("../../src/framework/capabilities/Emotes/shared/Keyframes")
local WheelSlots = require("../../src/framework/capabilities/Emotes/shared/WheelSlots")

local catalog = Catalog.catalog(nil)
local wheel = WheelSlots.defaultWheel(catalog)
Assert.equal(wheel[1], "Wave", "slot 1 defaults to Wave")
Assert.equal(wheel[2], "JumpJoy", "slot 2 defaults to JumpJoy")
Assert.equal(wheel[3], "DiscoDance", "slot 3 defaults to DiscoDance")
Assert.equal(wheel[4], nil, "slot 4 starts empty")

local owned = Catalog.defaultOwned(catalog)
local okLocked, _, reasonLocked = WheelSlots.equip(wheel, owned, "Spin", nil)
Assert.equal(okLocked, false, "cannot equip locked emote")
Assert.equal(reasonLocked, "not owned", "reports not owned")

owned.Spin = true
local okEquip, slot = WheelSlots.equip(wheel, owned, "Spin", nil)
Assert.isTrue(okEquip, "equips owned emote")
Assert.equal(slot, 4, "uses first free slot")

local okMove, movedSlot = WheelSlots.equip(wheel, owned, "Spin", 7)
Assert.isTrue(okMove, "moves emote to explicit slot")
Assert.equal(movedSlot, 7, "moves to slot 7")
Assert.equal(wheel[4], nil, "clears previous slot when moving")

Assert.isTrue(WheelSlots.unequip(wheel, 7), "unequips slot 7")
Assert.equal(wheel[7], nil, "slot 7 is empty after unequip")
Assert.equal(WheelSlots.unequip(wheel, 7), false, "unequip empty slot returns false")

local ox, oy = WheelSlots.radialOffset(1, 8, 120)
Assert.isTrue(math.abs(ox) < 0.001, "slot 1 x offset is ~0")
Assert.isTrue(math.abs(oy + 120) < 0.001, "slot 1 y offset is -radius")

for _, emote in ipairs(catalog) do
    for _, t in { 0, 0.5, 1.2 } do
        local pose = Keyframes.evaluate(emote.Id, t)
        local count = 0
        for _, jp in pairs(pose) do
            count += 1
            Assert.isTrue(jp.rx == jp.rx and jp.ry == jp.ry and jp.rz == jp.rz, emote.Id .. " finite angles")
        end
        Assert.isTrue(count > 0, emote.Id .. " has at least one joint pose")
    end
end

print("Emotes/Wheel tests passed")
