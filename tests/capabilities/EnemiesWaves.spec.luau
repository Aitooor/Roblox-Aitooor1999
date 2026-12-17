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

local function countArchetype(plan: Waves.WavePlan, archetype: Waves.Archetype): number
    local total = 0
    for _, spawn in ipairs(plan.spawns) do
        if spawn.archetype == archetype then
            total += 1
        end
    end
    return total
end

Assert.equal(#w1.spawns, w1.count, "spawns match enemy count")
Assert.equal(countArchetype(w1, "Chaser"), w1.count, "wave 1 has only Chasers")
Assert.equal(countArchetype(w1, "Ranged"), 0, "wave 1 has no Ranged")

local w2 = Waves.planWave(2, defaults)
Assert.isTrue(countArchetype(w2, "Ranged") > 0, "wave 2 introduces Ranged")
Assert.equal(countArchetype(w2, "Brute"), 0, "wave 2 has no Brute")
Assert.equal(countArchetype(w2, "Boss"), 0, "wave 2 has no Boss")

local w3 = Waves.planWave(3, defaults)
Assert.equal(w3.count, 8, "wave 3 adds CountPerWave per step")
Assert.isTrue(w3.hp > w1.hp, "hp scales up across waves")
Assert.isTrue(w3.speed > w1.speed, "speed scales up across waves")
Assert.isTrue(countArchetype(w3, "Brute") > 0, "wave 3 introduces Brute")

local w5 = Waves.planWave(5, defaults)
Assert.equal(countArchetype(w5, "Boss"), 1, "wave 5 spawns 1 Boss")
local boss = w5.spawns[1]
Assert.equal(boss.archetype, "Boss", "first spawn on wave 5 is Boss")
Assert.equal(boss.reward, w5.reward * 5, "boss grants 5x reward")
Assert.isTrue(boss.sizeScale > 1.5, "boss is giant")
Assert.isTrue(boss.hp > w5.hp, "boss has more hp than base")

local w5Again = Waves.planWave(5, defaults)
for index = 1, #w5.spawns do
    Assert.equal(w5.spawns[index].archetype, w5Again.spawns[index].archetype, "archetype plan is deterministic")
end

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
