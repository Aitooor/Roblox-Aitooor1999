--!strict
-- Pure unit specs for GrowBrainrotEgg catalogs, math, boss rewards, and i18n.

local Brainrots = require("../../src/games/grow-brainrot-egg/shared/Brainrots")
local Eggs = require("../../src/games/grow-brainrot-egg/shared/Eggs")
local LocalePack = require("../../src/games/grow-brainrot-egg/shared/LocalePack")
local MeteorMath = require("../../src/games/grow-brainrot-egg/shared/MeteorMath")
local Mutations = require("../../src/games/grow-brainrot-egg/shared/Mutations")
local Tools = require("../../src/games/grow-brainrot-egg/shared/Tools")
local Version = require("../../src/games/grow-brainrot-egg/shared/Version")

assert(Version.LABEL == "0.1.0-alpha", "expected SemVer 0.1.0-alpha")
assert(#Mutations.list() == 7, "expected 7 mutations")
assert(#Brainrots.list() == 20, "expected 20 brainrot creatures")
assert(#Eggs.list() == 5, "expected 5 eggs")
assert(#Tools.list() == 8, "expected 8 tools")

for _, m in ipairs(Mutations.list()) do
    assert(m.mult >= 1 and m.weight > 0, "invalid mutation " .. m.id)
end
for _, b in ipairs(Brainrots.list()) do
    assert(b.baseCps > 0 and b.weight > 0, "invalid brainrot " .. b.id)
end
for _, e in ipairs(Eggs.list()) do
    assert(e.cost > 0 and e.hatchSec > 0, "invalid egg " .. e.id)
end
for _, t in ipairs(Tools.list()) do
    assert(t.damage > 0 and t.cooldown > 0 and t.cost >= 0, "invalid tool " .. t.id)
end

assert(MeteorMath.rebirthMultiplier(0) == 1, "r0 mult")
assert(MeteorMath.rebirthMultiplier(2) == 2, "r2 mult")
assert(MeteorMath.rebirthCost(1) > MeteorMath.rebirthCost(0), "rebirth cost grows")
assert(MeteorMath.hitDamage(10, 2, 1.5) == 30, "hit damage scaling")
assert(MeteorMath.creatureCps(10, 5, 2) == 100, "creature cps scaling")

local rewards = MeteorMath.bossRewards({ a = 500, b = 300, c = 150, d = 50 }, 1000)
assert(rewards.a.rank == 1 and rewards.a.bonusEggs == 3, "rank 1 gets 3 eggs")
assert(rewards.b.rank == 2 and rewards.b.bonusEggs == 2, "rank 2 gets 2 eggs")
assert(rewards.c.rank == 3 and rewards.c.bonusEggs == 1, "rank 3 gets 1 egg")
assert(rewards.d.rank == 4 and rewards.d.bonusEggs == 0 and rewards.d.coins > 0, "rank 4 gets coins")

local fixedRng = function()
    return 0.5
end
local rolled = MeteorMath.hatchRoll(Eggs.list()[1], Brainrots.list(), Mutations.list(), fixedRng, 1, "galaxy")
assert(rolled.mutationId == "galaxy" and rolled.cps > 0, "hatch roll honors essence mutation")

assert(LocalePack.t("es", "tools") == "PICOS", "es localization")
assert(LocalePack.t("fr", "tools") == "TOOLS", "fallback to en")

print("GrowBrainrotEgg.spec.luau OK")
