--!strict
-- Run headless: luau tests/capabilities/EmotesCatalog.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Catalog = require("../../src/framework/capabilities/Emotes/shared/Catalog")

local catalog = Catalog.catalog(nil)
Assert.equal(#catalog, 4, "default catalog has 4 emotes")

local wave = Catalog.getEmote(catalog, "Wave")
Assert.notNil(wave, "includes Wave")
Assert.notNil(Catalog.getEmote(catalog, "Spin"), "includes Spin")
Assert.notNil(Catalog.getEmote(catalog, "JumpJoy"), "includes JumpJoy")
Assert.notNil(Catalog.getEmote(catalog, "VictoryPose"), "includes VictoryPose")
Assert.equal(Catalog.getEmote(catalog, "Missing"), nil, "unknown emote returns nil")

local owned: { [string]: boolean } = {}
local okPoor, reasonPoor = Catalog.canUnlock(owned, 20, wave :: Catalog.Emote)
Assert.equal(okPoor, false, "cannot unlock without enough coins")
Assert.equal(reasonPoor, "not enough coins", "reports insufficient coins")

local okBuy, reasonBuy = Catalog.canUnlock(owned, 50, wave :: Catalog.Emote)
Assert.isTrue(okBuy, "can unlock with exact cost")
Assert.equal(reasonBuy, nil, "no refusal reason when affordable")

owned.Wave = true
local okOwned, reasonOwned = Catalog.canUnlock(owned, 999, wave :: Catalog.Emote)
Assert.equal(okOwned, false, "cannot unlock already owned emote")
Assert.equal(reasonOwned, "already owned", "reports already owned")

local rows = Catalog.snapshot(catalog, owned)
Assert.isTrue(rows[1].Owned, "snapshot marks owned emote")
Assert.equal(rows[2].Owned, false, "snapshot marks unowned emote")

print("Emotes/Catalog tests passed")
