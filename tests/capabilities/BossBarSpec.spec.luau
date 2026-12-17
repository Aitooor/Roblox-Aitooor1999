--!strict
-- Run headless: luau tests/capabilities/BossBarSpec.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Spec = require("../../src/framework/capabilities/BossBar/shared/Spec")

local defaults = Spec.resolve(nil)
Assert.equal(defaults.Title, "BOSS", "default boss title")
Assert.equal(defaults.Width, 420, "default width")
Assert.equal(defaults.BarColor[1], 210, "default bar red channel")

local custom = Spec.resolve({
    BossBar = { Title = "OVERLORD", Width = 500, BarColor = { 255, 80, 120 } },
})
Assert.equal(custom.Title, "OVERLORD", "respects custom title")
Assert.equal(custom.Width, 500, "respects custom width")
Assert.equal(custom.BarColor[2], 80, "respects custom bar color")

Assert.equal(Spec.progress(500, 1000), 0.5, "50% progress")
Assert.equal(Spec.progress(1500, 1000), 1, "clamps progress to 1")
Assert.equal(Spec.progress(-10, 1000), 0, "clamps negative HP to 0")
Assert.equal(Spec.progress(100, 0), 0, "handles 0 maxHp")

Assert.equal(Spec.formatHp(750, 1500), "750 / 1500", "formats HP text")
Assert.equal(Spec.formatHp(-5, 100), "0 / 100", "clamps negative HP in text")

local none = Spec.selectBoss({
    { archetype = "Chaser", alive = true, hp = 50, maxHp = 50 },
})
Assert.isTrue(not none.active, "no boss active when only Chaser exists")

local deadBoss = Spec.selectBoss({
    { archetype = "Boss", alive = false, hp = 0, maxHp = 1000 },
})
Assert.isTrue(not deadBoss.active, "dead boss is not active")

local activeBoss = Spec.selectBoss({
    { archetype = "Chaser", alive = true, hp = 50, maxHp = 50 },
    { archetype = "Boss", alive = true, hp = 850, maxHp = 1200, name = "Dread King" },
})
Assert.isTrue(activeBoss.active, "active boss detected")
Assert.equal(activeBoss.name, "Dread King", "boss name preserved")
Assert.equal(activeBoss.hp, 850, "boss hp preserved")
Assert.equal(activeBoss.maxHp, 1200, "boss maxHp preserved")

print("BossBar/Spec tests passed")
