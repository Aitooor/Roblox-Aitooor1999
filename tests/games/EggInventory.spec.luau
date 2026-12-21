--!strict
local add = require("../../src/games/grow-brainrot-egg/shared/PetInventory")
local pet = { id = "duck", baseCps = 3, rarity = "Common" }
local normal = { id = "normal", mult = 1 }
local p: any = { autoSell = true, ownedPasses = {}, creatures = {} }
assert(add(p, pet, normal) == 0)
assert(add(p, pet, normal) == 0)
p.ownedPasses.super_magnet = true
assert(add(p, pet, normal) == 90 and #p.creatures == 2)
assert(add(p, pet, { id = "ice", mult = 3 }) == 0)
assert(p.creatures[3].baseCps == 9)
p.autoSell = false
assert(add(p, pet, normal) == 0)
p.autoSell = true
table.clear(p.creatures)
assert(add(p, pet, normal) == 0)
pet.rarity = "Rare"
assert(add(p, pet, normal) == 0)
print("Egg inventory OK")
