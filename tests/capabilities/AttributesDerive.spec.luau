--!strict

local Assert = require("../../src/test/testkit/Assert")
local Derive = require("../../src/framework/capabilities/Attributes/shared/Derive")

-- Frozen gear and passive inputs from the retired game.
local novice = Derive.calc({
    Base = 1,
    Job = 1,
    Points = 0,
    Attr = { [1] = 1, [2] = 1, [3] = 1, [4] = 1, [5] = 1, [6] = 1 },
    Weapon = "sword",
}, { { Stat = "ATK", Amount = 5 } })
Assert.equal(novice.ATK, 12, "novice ATK == 12")
Assert.equal(novice.MATK, 9, "novice MATK == 9")
Assert.equal(novice.DEF, 0, "novice DEF == 0")
Assert.equal(novice.hp, 100, "novice hp == 100")
Assert.equal(novice.sp, 40, "novice sp == 40")
Assert.isTrue(math.abs(novice.range - 6.7) < 0.001, "novice melee range == 6.7")
Assert.equal(novice.crit, 2, "novice crit == 2")
Assert.equal(novice.regen, 2, "novice regen == 2")
Assert.equal(novice.hpRegen, 1, "novice hpRegen == 1")
Assert.equal(novice.restSP, 5, "novice restSP == 5")
Assert.equal(novice.restHP, 4, "novice restHP == 4")

local sword = Derive.calc({
    Base = 15,
    Job = 10,
    Points = 0,
    Attr = { 20, 10, 16, 4, 12, 5 },
    Weapon = "sword",
}, {
    { Stat = "ATK", Amount = 5 },
    { Stat = "STR", Amount = 1 },
    { Stat = "STR", Amount = 1 },
    { Stat = "DEF", Amount = 4 },
    { Stat = "DEF", Amount = 4 },
    { Stat = "VIT", Amount = 1 },
}, { HpRegen = 2, Atk = 3, StatBonuses = {}, Hp = 45, Def = 4 })
Assert.equal(sword.STR, 22, "swordsman STR with cards == 22")
Assert.equal(sword.VIT, 17, "swordsman VIT with onyx shield == 17")
Assert.equal(sword.ATK, 75, "swordsman ATK == 75")
Assert.equal(sword.DEF, 16, "swordsman DEF == 16")
Assert.equal(sword.hp, 413, "swordsman hp == 413")
Assert.equal(sword.hpRegen, 7, "swordsman hpRegen == 7")

local archer = Derive.calc(
    {
        Base = 16,
        Job = 12,
        Points = 0,
        Attr = { 5, 12, 8, 4, 20, 10 },
        Weapon = "dawn",
    },
    { { Stat = "ATK", Amount = 12 } },
    { CritCap = 75, StatBonuses = { DEX = 8 }, DelayFloor = 0.29, Crit = 5, Delay = -0.06 }
)
Assert.equal(archer.DEX, 28, "archer DEX == 28")
Assert.equal(archer.range, 30, "archer bow range == 30")
Assert.equal(archer.ATK, 97, "archer ATK == 97")
Assert.equal(archer.crit, 25, "archer crit == 25")

local mage = Derive.calc({
    Base = 20,
    Job = 15,
    Points = 0,
    Attr = { 2, 8, 10, 30, 12, 6 },
    Weapon = "staff",
}, { { Stat = "MATK", Amount = 7 } }, {
    RestSp = 4,
    Fire = 1.1,
    StatBonuses = { INT = 6 },
    SpRegen = 3,
    Sp = 12,
    Hp = 16,
    Def = 2,
})
Assert.equal(mage.INT, 36, "mage INT == 36")
Assert.equal(mage.MATK, 105, "mage MATK == 105")
Assert.equal(mage.sp, 157, "mage sp == 157")
Assert.isTrue(math.abs((mage.fire :: number) - 1.10) < 0.0001, "mage fire == 1.10")
Assert.equal(mage.regen, 10, "mage SP regen == 10")
Assert.equal(mage.restSP, 15, "mage restSP == 15")

local thief = Derive.calc({
    Base = 10,
    Job = 8,
    Points = 0,
    Attr = { 10, 20, 8, 2, 10, 8 },
    Weapon = "dagger",
}, nil, { CritCap = 75, Crit = 10, Atk = 4, StatBonuses = { AGI = 6 } })
Assert.isTrue(math.abs(thief.delay - 0.32) < 0.0001, "thief dagger delay floored at 0.32")

print("Attributes/Derive tests passed")
