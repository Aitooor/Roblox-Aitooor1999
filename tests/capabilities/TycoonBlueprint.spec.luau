--!strict
-- Run headless: luau tests/capabilities/TycoonBlueprint.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Blueprint = require("../../src/framework/capabilities/Tycoon/shared/Blueprint")

local defaults = Blueprint.normalise(nil)
Assert.equal(#defaults, 4, "default tycoon blueprint has four pads")

local starter = Blueprint.find(defaults, "starter_dropper")
Assert.notNil(starter, "includes starter_dropper")
local upgrader = Blueprint.find(defaults, "ore_upgrader")
Assert.notNil(upgrader, "includes ore_upgrader")

Assert.equal(Blueprint.unlockKey(starter :: Blueprint.Pad), "tycoon_pad_starter_dropper", "unlock key is stable")

local unlocked: { [string]: boolean } = {}
local okDep, reasonDep = Blueprint.canPurchase(upgrader :: Blueprint.Pad, unlocked, 500)
Assert.equal(okDep, false, "cannot buy pad before dependency is unlocked")
Assert.equal(reasonDep, "missing dependency", "missing dependency reports reason")

local okStart = Blueprint.canPurchase(starter :: Blueprint.Pad, unlocked, 0)
Assert.isTrue(okStart, "can buy starter pad with 0 cost")

unlocked["starter_dropper"] = true
Assert.isTrue(Blueprint.dependenciesMet(upgrader :: Blueprint.Pad, unlocked), "dependency met after starter unlocked")

local okPoor, reasonPoor = Blueprint.canPurchase(upgrader :: Blueprint.Pad, unlocked, 25)
Assert.equal(okPoor, false, "cannot buy pad without enough coins")
Assert.equal(reasonPoor, "not enough coins", "insufficient coins reports reason")

local okBuy = Blueprint.canPurchase(upgrader :: Blueprint.Pad, unlocked, 50)
Assert.isTrue(okBuy, "can buy pad with exact cost")

unlocked["ore_upgrader"] = true
local okDup, reasonDup = Blueprint.canPurchase(upgrader :: Blueprint.Pad, unlocked, 999)
Assert.equal(okDup, false, "cannot buy already owned pad")
Assert.equal(reasonDup, "already owned", "already owned reports reason")

Assert.equal(Blueprint.totalIncomePerSec(defaults, unlocked), 7, "total income sums unlocked pads")

local custom = Blueprint.normalise({
    Tycoon = {
        Pads = {
            { Id = "base", Name = "Base", Cost = 10, IncomePerSec = 3, Position = { 0, 1, 0 } },
            { Id = "next", Name = "Next", Cost = 40, Depends = { "base" }, IncomePerSec = 8, Position = { 8, 1, 0 } },
        },
    },
})
Assert.equal(#custom, 2, "custom pads override defaults")
Assert.equal(custom[2].IncomePerSec, 8, "custom income is preserved")

local function rejects(value: any): boolean
    local ok = pcall(function()
        Blueprint.normalise(value)
    end)
    return not ok
end

Assert.isTrue(rejects({ Tycoon = { Pads = { { Id = "bad", Cost = -5 } } } }), "rejects negative cost")
Assert.isTrue(rejects({ Tycoon = { Pads = { { Id = "a" }, { Id = "a" } } } }), "rejects duplicate pad ids")
Assert.isTrue(rejects({ Tycoon = { Pads = { { Id = "a", Depends = { "missing" } } } } }), "rejects unknown dependency")
Assert.isTrue(rejects({ Tycoon = { Pads = { { Id = "a", Depends = { "a" } } } } }), "rejects self dependency")

print("Tycoon/Blueprint tests passed")
