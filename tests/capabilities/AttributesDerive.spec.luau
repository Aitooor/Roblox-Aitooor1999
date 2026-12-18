--!strict
-- Headless parity tests pinning Lumen 0.8.4 R.calc(s) derived stats across classes.
-- Run headless: luau tests/capabilities/AttributesDerive.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Derive = require("../../src/framework/capabilities/Attributes/shared/Derive")
local Cards = require("../../src/games/lumen/data/Cards")
local Items = require("../../src/games/lumen/data/Items")
local Stats = require("../../src/games/lumen/data/Stats")

-- 1. Novice Lv1 with starter sword (eq = { 1 })
local novice = Derive.calc({
    Base = 1,
    Job = 1,
    Points = 0,
    Attr = Stats.initialAttr(),
    Weapon = "sword",
}, Items.bonusesOf({ 1 }, nil, Cards))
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

-- 2. Swordsman (class 1) Lv15 with gear + socketed cards
local swordEq = { 1, 17, 21 }
local swordSockets = { ["1"] = { 1, 15 } }
local sword = Derive.calc({
    Base = 15,
    Job = 10,
    Points = 0,
    Attr = { 20, 10, 16, 4, 12, 5 },
    Weapon = "sword",
}, Items.bonusesOf(swordEq, swordSockets, Cards), Stats.passiveMod(1, { [4] = 5, [7] = 4, [8] = 3 }))
Assert.equal(sword.STR, 22, "swordsman STR with cards == 22")
Assert.equal(sword.VIT, 17, "swordsman VIT with onyx shield == 17")
Assert.equal(sword.ATK, 75, "swordsman ATK == 75")
Assert.equal(sword.DEF, 16, "swordsman DEF == 16")
Assert.equal(sword.hp, 413, "swordsman hp == 413")
Assert.equal(sword.hpRegen, 7, "swordsman hpRegen == 7")

-- 3. Archer (class 2) Lv16 with Arco del alba ("dawn")
local archer = Derive.calc({
    Base = 16,
    Job = 12,
    Points = 0,
    Attr = { 5, 12, 8, 4, 20, 10 },
    Weapon = "dawn",
}, Items.bonusesOf({ 29 }, nil, Cards), Stats.passiveMod(2, { [4] = 4, [7] = 5, [8] = 5 }))
Assert.equal(archer.DEX, 28, "archer DEX == 28")
Assert.equal(archer.range, 30, "archer bow range == 30")
Assert.equal(archer.ATK, 97, "archer ATK == 97")
Assert.equal(archer.crit, 25, "archer crit == 25")

-- 4. Mage (class 3) Lv20 with Vara de nacar
local mage = Derive.calc({
    Base = 20,
    Job = 15,
    Points = 0,
    Attr = { 2, 8, 10, 30, 12, 6 },
    Weapon = "staff",
}, Items.bonusesOf({ 13 }, nil, Cards), Stats.passiveMod(3, { [4] = 6, [8] = 4, [13] = 5, [14] = 4, [16] = 3 }))
Assert.equal(mage.INT, 36, "mage INT == 36")
Assert.equal(mage.MATK, 105, "mage MATK == 105")
Assert.equal(mage.sp, 157, "mage sp == 157")
Assert.isTrue(math.abs((mage.fire :: number) - 1.10) < 0.0001, "mage fire == 1.10")
Assert.equal(mage.regen, 10, "mage SP regen == 10")
Assert.equal(mage.restSP, 15, "mage restSP == 15")

-- 5. Thief (class 4) dagger delay reduction
local thief = Derive.calc({
    Base = 10,
    Job = 8,
    Points = 0,
    Attr = { 10, 20, 8, 2, 10, 8 },
    Weapon = "dagger",
}, nil, Stats.passiveMod(4, { [4] = 3, [7] = 5, [8] = 4 }))
Assert.isTrue(math.abs(thief.delay - 0.32) < 0.0001, "thief dagger delay floored at 0.32")

print("Attributes/Derive tests passed")
