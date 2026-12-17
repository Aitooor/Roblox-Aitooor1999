--!strict
-- Run headless: luau tests/capabilities/EnemiesWaves.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Waves = require("../../src/framework/capabilities/Enemies/shared/Waves")

local defaults = Waves.resolve(nil)
Assert.equal(defaults.BaseCount, 4, "default wave starts with 4 enemies")
Assert.equal(defaults.BaseHp, 30, "default base hp is 30")

local w1 = Waves.planWave(1, defaults)
Assert.equal(w1.wave, 1, "wave 1 index")
Assert.equal(w1.count, 4, "wave 1 enemy count")
Assert.equal(#w1.spawnAngles, 4, "spawn angles match enemy count")
Assert.equal(w1.hp, 30, "wave 1 hp")

local w3 = Waves.planWave(3, defaults)
Assert.equal(w3.count, 8, "wave 3 adds CountPerWave per step")
Assert.isTrue(w3.hp > w1.hp, "hp scales up across waves")
Assert.isTrue(w3.speed > w1.speed, "speed scales up across waves")

local custom = Waves.resolve({
    Enemies = { BaseCount = 6, CountPerWave = 3, BaseHp = 50, HpGrowth = 1.5 },
})
local cw2 = Waves.planWave(2, custom)
Assert.equal(cw2.count, 9, "custom count scaling")
Assert.equal(cw2.hp, 75, "custom hp scaling")

local okBad = pcall(function()
    Waves.planWave(0, defaults)
end)
Assert.isTrue(not okBad, "rejects wave 0")

print("Enemies/Waves tests passed")
