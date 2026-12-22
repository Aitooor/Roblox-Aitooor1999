--!strict
-- Pure unit specs for GrowBrainrotEgg catalogs, math, avatars, monetization, climates, and i18n.

local Avatars = require("../../src/games/grow-brainrot-egg/shared/Avatars")
local Brainrots = require("../../src/games/grow-brainrot-egg/shared/Brainrots")
local Climates = require("../../src/games/grow-brainrot-egg/shared/Climates")
local Eggs = require("../../src/games/grow-brainrot-egg/shared/Eggs")
local LocalePack = require("../../src/games/grow-brainrot-egg/shared/LocalePack")
local MeteorMath = require("../../src/games/grow-brainrot-egg/shared/MeteorMath")
local MonetizationIds = require("../../src/games/grow-brainrot-egg/shared/MonetizationIds")
local Mutations = require("../../src/games/grow-brainrot-egg/shared/Mutations")
local Tools = require("../../src/games/grow-brainrot-egg/shared/Tools")
local Version = require("../../src/games/grow-brainrot-egg/shared/Version")

assert(Version.SEMVER == "10.0.0-beta1" and Version.RELEASE_TAG == "v" .. Version.SEMVER, "v10 beta tag")
assert(#Mutations.list() == 7, "expected 7 mutations")
assert(#Brainrots.list() == 20, "expected 20 brainrot creatures")
assert(#Eggs.list() == 5, "expected 5 eggs")
assert(#Tools.list() == 8, "expected 8 tools")
assert(
    #Avatars.list() == 7 and Avatars.byId(1) ~= nil and (Avatars.byId(1) :: any).source == "free",
    "7 avatars, #1 free"
)
assert(#Climates.list() == 5 and Climates.byIndex(6).id == "clear", "5 climates wrap")
assert(#MonetizationIds.list() >= 15 and MonetizationIds.byKey("server_meteor_shower") ~= nil, "monetization catalog")
local productCount = 0
local passCount = 0
for _, item in ipairs(MonetizationIds.list()) do
    assert(item.robux > 0 and item.label ~= "", "invalid monetization item " .. item.key)
    assert(MonetizationIds.byKey(item.key) == item, "byKey mismatch " .. item.key)
    if item.kind == "product" then
        productCount += 1
    elseif item.kind == "pass" then
        passCount += 1
    else
        error("unexpected monetization kind " .. item.kind)
    end
end
assert(productCount == 15 and passCount == 8, "expected 15 products and 8 passes")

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

assert(MeteorMath.rebirthMultiplier(2) == 2, "r2 mult")
assert(MeteorMath.rebirthCost(1) > MeteorMath.rebirthCost(0), "rebirth cost grows")
assert(MeteorMath.hitDamage(10, 2, 1.5) == 30, "hit damage scaling")
assert(MeteorMath.creatureCps(10, 5, 2) == 100, "creature cps scaling")

local rewards = MeteorMath.bossRewards({ a = 500, b = 300, c = 150, d = 50 }, 1000)
assert(rewards.a.rank == 1 and rewards.a.bonusEggs == 3, "rank 1 gets 3 eggs")
assert(rewards.b.rank == 2 and rewards.b.bonusEggs == 2, "rank 2 gets 2 eggs")
assert(rewards.c.rank == 3 and rewards.c.bonusEggs == 1, "rank 3 gets 1 egg")
assert(rewards.d.rank == 4 and rewards.d.bonusEggs == 0 and rewards.d.coins > 0, "rank 4 gets coins")

local rolled = MeteorMath.hatchRoll(Eggs.list()[1], Brainrots.list(), Mutations.list(), function()
    return 0.5
end, 1, "galaxy")
assert(rolled.mutationId == "galaxy" and rolled.cps > 0, "hatch roll honors essence mutation")

assert(LocalePack.t("es", "store") == "TIENDA", "es store localization")
assert(LocalePack.t("unknown", "tools") == "TOOLS", "fallback to en")

print("GrowBrainrotEgg.spec.luau OK")
for index, locale in string.split("en-US es-ES pt-BR fr-FR de-DE it-IT ru-RU ja-JP ko-KR zh-CN id-ID tr-TR", " ") do
    local coins =
        string.split("COINS MONEDAS MOEDAS PIÈCES MÜNZEN MONETE МОНЕТЫ コイン 코인 金币 KOIN ALTIN", " ")
    assert(LocalePack.t(string.upper(locale), "coins") == coins[index], locale)
end
assert(LocalePack.t(nil, "missing") == "missing", "missing locale key fallback")
