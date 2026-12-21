--!strict
-- Unit tests for GiftCatalog definitions and gifting validation.

local GiftCatalog = require("../../src/games/grow-brainrot-egg/shared/GiftCatalog")

local list = GiftCatalog.list()
assert(#list == 3, "Expected 3 giftable items")

local meteor = GiftCatalog.byId("gift_meteor_egg")
assert(meteor ~= nil and meteor.cost == 500 and meteor.kind == "egg", "Invalid meteor egg gift")
assert(meteor.eggId == "meteor_egg" and meteor.amount == 1 and meteor.label == "Meteor Egg", "Bad meteor metadata")

local neon = GiftCatalog.byId("gift_neon_egg")
assert(neon ~= nil and neon.cost == 2500 and neon.kind == "egg", "Invalid neon egg gift")
assert(neon.eggId == "neon_egg" and neon.amount == 1 and neon.label == "Neon Egg", "Bad neon metadata")

local spins = GiftCatalog.byId("gift_spins_x2")
assert(spins ~= nil and spins.cost == 1200 and spins.kind == "spins", "Invalid spins gift")
assert(spins.eggId == nil and spins.amount == 2 and spins.label == "2x Spins", "Bad spins metadata")

assert(GiftCatalog.byId("gift_missing") == nil, "Expected nil for unknown gift")

local okSelf, errSelf = GiftCatalog.canGift(10, 10, 5000, "gift_meteor_egg")
assert(not okSelf and errSelf == "self", "Expected self-gift rejection")

local okBad, errBad = GiftCatalog.canGift(10, 20, 5000, "gift_nope")
assert(not okBad and errBad == "unknown", "Expected unknown gift rejection")

local okPoor, errPoor = GiftCatalog.canGift(10, 20, 499, "gift_meteor_egg")
assert(not okPoor and errPoor == "coins", "Expected insufficient coins rejection")

local okExact, errExact = GiftCatalog.canGift(10, 20, 500, "gift_meteor_egg")
assert(okExact and errExact == nil, "Expected exact-cost gift allowed")

local okSpins, errSpins = GiftCatalog.canGift(10, 20, 1200, "gift_spins_x2")
assert(okSpins and errSpins == nil, "Expected spins gift allowed")

print("EggGift OK")
