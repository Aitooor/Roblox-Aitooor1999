--!strict
-- Run headless: luau tests/capabilities/MountsGarage.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Garage = require("../../src/framework/capabilities/Mounts/shared/Garage")

local catalog = Garage.catalog(nil)
Assert.equal(#catalog, 3, "default garage has 3 mounts")

local hover = Garage.getMount(catalog, "Hoverboard")
Assert.notNil(hover, "includes Hoverboard")
Assert.notNil(Garage.getMount(catalog, "TurboBoard"), "includes TurboBoard")
Assert.notNil(Garage.getMount(catalog, "StarGlider"), "includes StarGlider")
Assert.equal(Garage.getMount(catalog, "Missing"), nil, "unknown mount returns nil")

local owned: { [string]: boolean } = {}
local okPoor, reasonPoor = Garage.canUnlock(owned, 50, hover :: Garage.Mount)
Assert.equal(okPoor, false, "cannot unlock without enough coins")
Assert.equal(reasonPoor, "not enough coins", "reports insufficient coins")

local okBuy, reasonBuy = Garage.canUnlock(owned, 100, hover :: Garage.Mount)
Assert.isTrue(okBuy, "can unlock with exact cost")
Assert.equal(reasonBuy, nil, "no refusal reason when affordable")

owned.Hoverboard = true
local okOwned, reasonOwned = Garage.canUnlock(owned, 999, hover :: Garage.Mount)
Assert.equal(okOwned, false, "cannot unlock already owned mount")
Assert.equal(reasonOwned, "already owned", "reports already owned")

local rows = Garage.snapshot(catalog, owned, "Hoverboard")
Assert.isTrue(rows[1].Owned, "snapshot marks owned mount")
Assert.isTrue(rows[1].Equipped, "snapshot marks equipped mount")
Assert.equal(rows[2].Owned, false, "snapshot marks unowned mount")

print("Mounts/Garage tests passed")
