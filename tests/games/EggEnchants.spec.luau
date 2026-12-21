--!strict
-- Unit tests for EnchantRules definitions, cost scaling, rolling, and multipliers.

local EnchantRules = require("../../src/games/grow-brainrot-egg/shared/EnchantRules")

local list = EnchantRules.list()
assert(#list == 5, "Expected 5 enchants")

assert(EnchantRules.byId("power_1") ~= nil and EnchantRules.byId("power_1").label == "Power I", "Bad power_1")
assert(EnchantRules.byId("power_2") ~= nil and EnchantRules.byId("power_2").label == "Power II", "Bad power_2")
assert(EnchantRules.byId("fortune") ~= nil and EnchantRules.byId("fortune").label == "Fortune", "Bad fortune")
assert(EnchantRules.byId("lucky") ~= nil and EnchantRules.byId("lucky").label == "Lucky", "Bad lucky")
assert(EnchantRules.byId("cosmic") ~= nil and EnchantRules.byId("cosmic").label == "Cosmic", "Bad cosmic")
assert(EnchantRules.byId("unknown") == nil, "Expected nil for unknown enchant")
assert(EnchantRules.byId(nil) == nil, "Expected nil for nil enchant")

assert(EnchantRules.rollCost(-2) == 1000, "Negative rebirths should clamp to 0")
assert(EnchantRules.rollCost(0) == 1000, "Bad rollCost at 0 rebirths")
assert(EnchantRules.rollCost(3) == 4000, "Bad rollCost at 3 rebirths")

assert(EnchantRules.roll(function()
    return 0
end).id == "power_1", "Roll 0 should pick power_1")
assert(EnchantRules.roll(function()
    return 0.36
end).id == "power_2", "Roll 0.36 should pick power_2")
assert(EnchantRules.roll(function()
    return 0.56
end).id == "fortune", "Roll 0.56 should pick fortune")
assert(EnchantRules.roll(function()
    return 0.78
end).id == "lucky", "Roll 0.78 should pick lucky")
assert(EnchantRules.roll(function()
    return 0.96
end).id == "cosmic", "Roll 0.96 should pick cosmic")
assert(EnchantRules.roll(function()
    return 1.5
end).id == "cosmic", "Clamped roll should pick cosmic")

assert(EnchantRules.dmgMult("power_1") == 1.25, "Bad power_1 dmgMult")
assert(EnchantRules.dmgMult("power_2") == 1.60, "Bad power_2 dmgMult")
assert(EnchantRules.dmgMult("cosmic") == 1.80, "Bad cosmic dmgMult")
assert(EnchantRules.dmgMult(nil) == 1, "Bad nil dmgMult")
assert(EnchantRules.coinMult("fortune") == 1.35, "Bad fortune coinMult")
assert(EnchantRules.coinMult("power_1") == 1, "Bad power_1 coinMult")
assert(EnchantRules.luckMult("lucky") == 1.30, "Bad lucky luckMult")
assert(EnchantRules.luckMult("cosmic") == 1.25, "Bad cosmic luckMult")
assert(EnchantRules.luckMult("missing") == 1, "Bad missing luckMult")

print("EggEnchants OK")
