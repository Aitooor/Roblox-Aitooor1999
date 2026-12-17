--!strict
-- Run headless: luau tests/capabilities/PetsCatalog.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Catalog = require("../../src/framework/capabilities/Pets/shared/Catalog")

local defaults = Catalog.normalise(nil)
Assert.equal(#defaults, 3, "default pet catalog has three pets")
local slime = Catalog.find(defaults, "spark_slime")
Assert.notNil(slime, "includes spark_slime")
Assert.equal(Catalog.ownedKey(slime :: Catalog.Pet), "pet_owned_spark_slime", "owned key is stable")

local okPoor, reasonPoor = Catalog.canBuy(slime :: Catalog.Pet, false, 10)
Assert.equal(okPoor, false, "cannot buy pet without enough coins")
Assert.equal(reasonPoor, "not enough coins", "insufficient coins reports reason")

local okBuy, reasonBuy = Catalog.canBuy(slime :: Catalog.Pet, false, 50)
Assert.isTrue(okBuy, "can buy pet with exact price")
Assert.equal(reasonBuy, nil, "valid purchase has no refusal reason")

local okOwned, reasonOwned = Catalog.canBuy(slime :: Catalog.Pet, true, 500)
Assert.equal(okOwned, false, "cannot buy already owned pet")
Assert.equal(reasonOwned, "already owned", "owned pet reports reason")

local okEquipUnowned, reasonUnowned = Catalog.canEquip(slime :: Catalog.Pet, false, nil)
Assert.equal(okEquipUnowned, false, "cannot equip unowned pet")
Assert.equal(reasonUnowned, "pet not owned", "unowned equip reports reason")

local okEquip, reasonEquip = Catalog.canEquip(slime :: Catalog.Pet, true, nil)
Assert.isTrue(okEquip, "can equip owned pet")
Assert.equal(reasonEquip, nil, "valid equip has no refusal reason")

local okAlreadyEq, reasonAlreadyEq = Catalog.canEquip(slime :: Catalog.Pet, true, "spark_slime")
Assert.equal(okAlreadyEq, false, "cannot equip already equipped pet")
Assert.equal(reasonAlreadyEq, "already equipped", "already equipped reports reason")

local rows = Catalog.snapshot(defaults, { spark_slime = true }, "spark_slime")
Assert.isTrue(rows[1].Owned, "snapshot marks owned pet")
Assert.isTrue(rows[1].Equipped, "snapshot marks equipped pet")
Assert.equal(rows[2].Owned, false, "snapshot marks unowned pet")

local custom = Catalog.normalise({
    Pets = {
        Catalog = {
            { Id = "dragon", Name = "Mini Dragon", Price = 300, Color = { 255, 60, 60 }, Size = 3 },
        },
    },
})
Assert.equal(#custom, 1, "custom catalog overrides defaults")
Assert.equal(custom[1].Name, "Mini Dragon", "custom name preserved")

local function rejects(value: any): boolean
    local ok = pcall(function()
        Catalog.normalise(value)
    end)
    return not ok
end

Assert.isTrue(rejects({ Pets = { Catalog = { { Id = "bad", Price = -1 } } } }), "rejects negative price")
Assert.isTrue(rejects({ Pets = { Catalog = { { Id = "bad", Color = { 300, 0, 0 } } } } }), "rejects invalid RGB")
Assert.isTrue(rejects({ Pets = { Catalog = { { Id = "a" }, { Id = "a" } } } }), "rejects duplicate pet ids")

print("Pets/Catalog tests passed")
