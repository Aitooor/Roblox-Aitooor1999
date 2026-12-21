--!strict
-- Pure unit specs for Brainrot FusionRules and Mutations integration.

local Brainrots = require("../../src/games/grow-brainrot-egg/shared/Brainrots")
local FusionRules = require("../../src/games/grow-brainrot-egg/shared/FusionRules")
local Mutations = require("../../src/games/grow-brainrot-egg/shared/Mutations")

local mutList = Mutations.list()
assert(#FusionRules.CHAIN == #mutList, "chain length must match Mutations.list")
for i, mutId in ipairs(FusionRules.CHAIN) do
    local m = Mutations.byId(mutId)
    assert(m ~= nil and m.id == mutList[i].id, "chain entry must match Mutations.list order: " .. mutId)
end

assert(FusionRules.nextMutation("normal") == "gold", "normal -> gold")
assert(FusionRules.nextMutation("gold") == "ice", "gold -> ice")
assert(FusionRules.nextMutation("ice") == "neon", "ice -> neon")
assert(FusionRules.nextMutation("neon") == "rainbow", "neon -> rainbow")
assert(FusionRules.nextMutation("rainbow") == "galaxy", "rainbow -> galaxy")
assert(FusionRules.nextMutation("galaxy") == "glitch", "galaxy -> glitch")
assert(FusionRules.nextMutation("glitch") == nil, "glitch is max tier")
assert(FusionRules.nextMutation("bogus") == nil, "unknown mutation returns nil")

assert(FusionRules.isAnnouncementTier("galaxy"), "galaxy announces")
assert(FusionRules.isAnnouncementTier("glitch"), "glitch announces")
assert(not FusionRules.isAnnouncementTier("rainbow"), "rainbow does not announce")
assert(not FusionRules.isAnnouncementTier("normal"), "normal does not announce")

local slime = Brainrots.byId("skibi_slime") :: Brainrots.Brainrot
local goldMut = Mutations.byId("gold") :: Mutations.Mutation
local galaxyMut = Mutations.byId("galaxy") :: Mutations.Mutation

local inv: { FusionRules.CreatureLike } = {
    { creatureId = slime.id, mutationId = "normal", baseCps = slime.baseCps },
    { creatureId = slime.id, mutationId = "normal", baseCps = slime.baseCps },
    { creatureId = "bonk_duck", mutationId = "glitch", baseCps = 75 },
}

local canTwo = FusionRules.canFuse(inv, slime.id, "normal")
assert(not canTwo, "cannot fuse with only 2 copies")

local okFail, unchanged, noneUp = FusionRules.apply(inv, slime.id, "normal", slime.baseCps, goldMut.mult)
assert(not okFail and unchanged == inv and noneUp == nil, "failed fuse is atomic")

table.insert(inv, { creatureId = slime.id, mutationId = "normal", baseCps = slime.baseCps })
table.insert(inv, { creatureId = slime.id, mutationId = "normal", baseCps = slime.baseCps })

local stacks = FusionRules.groupStacks(inv)
assert(#stacks == 1, "glitch excluded from fusable stacks")
assert(stacks[1].creatureId == slime.id and stacks[1].count == 4 and stacks[1].ready, "4x stack is ready")
assert(stacks[1].nextMutationId == "gold", "nextMutationId is gold")

local okCan, nextId = FusionRules.canFuse(inv, slime.id, "normal")
assert(okCan and nextId == "gold", "canFuse true with 4 copies")

local ok, nextList, upgraded = FusionRules.apply(inv, slime.id, "normal", slime.baseCps, goldMut.mult)
assert(ok and upgraded ~= nil, "fuse succeeds")
assert(#nextList == 3, "4 normal + 1 glitch -> 1 normal + 1 glitch + 1 gold")
assert(
    (upgraded :: FusionRules.CreatureLike).mutationId == "gold"
        and (upgraded :: FusionRules.CreatureLike).baseCps == slime.baseCps * goldMut.mult,
    "upgraded baseCps recalculated cleanly"
)

local rainbowInv: { FusionRules.CreatureLike } = {
    { creatureId = slime.id, mutationId = "rainbow", baseCps = slime.baseCps * 8 },
    { creatureId = slime.id, mutationId = "rainbow", baseCps = slime.baseCps * 8 },
    { creatureId = slime.id, mutationId = "rainbow", baseCps = slime.baseCps * 8 },
}
local okGal, galList, galUp = FusionRules.apply(rainbowInv, slime.id, "rainbow", slime.baseCps, galaxyMut.mult)
assert(okGal and #galList == 1 and galUp ~= nil, "rainbow -> galaxy fuse succeeds")
assert((galUp :: FusionRules.CreatureLike).baseCps == slime.baseCps * galaxyMut.mult, "galaxy cps exact")

print("EggFusion.spec.luau OK")
