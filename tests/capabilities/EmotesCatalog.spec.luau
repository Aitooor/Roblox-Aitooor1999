--!strict
-- Run headless: luau tests/capabilities/EmotesCatalog.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Catalog = require("../../src/framework/capabilities/Emotes/shared/Catalog")

local catalog = Catalog.catalog(nil)
Assert.equal(#catalog, 10, "default catalog has 10 emotes")

for _, id in
    {
        "Wave",
        "JumpJoy",
        "DiscoDance",
        "Spin",
        "Floss",
        "VictoryPose",
        "BrainrotVibe",
        "Griddy",
        "Levitate",
        "SigmaPose",
    }
do
    Assert.notNil(Catalog.getEmote(catalog, id), "includes " .. id)
end
Assert.equal(Catalog.getEmote(catalog, "Missing"), nil, "unknown emote returns nil")

local owned = Catalog.defaultOwned(catalog)
Assert.isTrue(owned.Wave, "Wave is free by default")
Assert.isTrue(owned.JumpJoy, "JumpJoy is free by default")
Assert.isTrue(owned.DiscoDance, "DiscoDance is free by default")
Assert.equal(owned.Spin, nil, "Spin starts locked")

local spin = Catalog.getEmote(catalog, "Spin") :: Catalog.Emote
local okPoor, reasonPoor = Catalog.canUnlock(owned, 20, spin)
Assert.equal(okPoor, false, "cannot unlock without enough coins")
Assert.equal(reasonPoor, "not enough coins", "reports insufficient coins")

local okBuy, reasonBuy = Catalog.canUnlock(owned, 100, spin)
Assert.isTrue(okBuy, "can unlock with exact cost")
Assert.equal(reasonBuy, nil, "no refusal reason when affordable")

owned.Spin = true
local okOwned, reasonOwned = Catalog.canUnlock(owned, 999, spin)
Assert.equal(okOwned, false, "cannot unlock already owned emote")
Assert.equal(reasonOwned, "already owned", "reports already owned")

local rows = Catalog.snapshot(catalog, owned, { [1] = "Wave", [4] = "Spin" }, "Spin")
Assert.isTrue(rows[1].Owned, "snapshot marks owned emote")
Assert.equal(rows[1].Slot, 1, "snapshot marks Wave in slot 1")
Assert.equal(rows[4].Slot, 4, "snapshot marks Spin in slot 4")
Assert.isTrue(rows[4].Active, "snapshot marks Spin active")
Assert.equal(rows[5].Owned, false, "snapshot marks Floss locked")

print("Emotes/Catalog tests passed")
