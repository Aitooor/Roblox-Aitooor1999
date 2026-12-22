--!strict
-- RC1 release smoke check for 12-language localization coverage and shared catalog counts.

local ROOT = "../../src/games/grow-brainrot-egg/shared/"
local Avatars = require(ROOT .. "Avatars")
local Brainrots = require(ROOT .. "Brainrots")
local ChestRules = require(ROOT .. "ChestRules")
local Eggs = require(ROOT .. "Eggs")
local EnchantRules = require(ROOT .. "EnchantRules")
local GiftCatalog = require(ROOT .. "GiftCatalog")
local LocalePack = require(ROOT .. "LocalePack")
local MasteryCatalog = require(ROOT .. "MasteryCatalog")
local MonetizationIds = require(ROOT .. "MonetizationIds")
local Mutations = require(ROOT .. "Mutations")
local Quests = require(ROOT .. "Quests")
local Tools = require(ROOT .. "Tools")

local LOCALES = { "en", "es", "pt", "fr", "de", "it", "ru", "ja", "ko", "zh", "id", "tr" }
local KEYS = { "fuse", "quests", "gift_to", "mastery", "enchant_roll", "free_chest", "vip_chest", "chest_ready" }

for _, locale in ipairs(LOCALES) do
    for _, key in ipairs(KEYS) do
        local text = LocalePack.t(locale, key)
        assert(type(text) == "string" and #text > 0 and text ~= key, `Missing {locale}.{key}`)
    end
end

local function expectCount(label: string, actual: number, expected: number)
    assert(actual == expected, `{label}: expected {expected}, got {actual}`)
end

expectCount("Avatars", #Avatars.list(), 7)
expectCount("Brainrots", #Brainrots.list(), 20)
expectCount("Mutations", #Mutations.list(), 7)
expectCount("Eggs", #Eggs.list(), 5)
expectCount("Tools", #Tools.list(), 8)
expectCount("MasteryCatalog", #MasteryCatalog.list(), 6)
expectCount("Quests", #Quests.list(), 4)
expectCount("ChestRules", #ChestRules.list(), 2)
expectCount("EnchantRules", #EnchantRules.list(), 5)
expectCount("GiftCatalog", #GiftCatalog.list(), 3)

local items = MonetizationIds.list()
expectCount("MonetizationIds", #items, 23)
local passes, products = 0, 0
for _, item in ipairs(items) do
    if item.kind == "pass" then
        passes += 1
    elseif item.kind == "product" then
        products += 1
    end
end
expectCount("Passes", passes, 8)
expectCount("Products", products, 15)

local seen: { [number]: boolean } = {}
for _, universe in { 10791950585, 10792505334 } do
    local activePasses, activeProducts = 0, 0
    for _, item in MonetizationIds.list(universe) do
        if item.id > 0 then
            assert(not seen[item.id], "Duplicate store ID: " .. item.key)
            seen[item.id] = true
            assert(MonetizationIds.byKey(item.key, universe) == item, "Store lookup mismatch")
            if item.kind == "pass" then
                activePasses += 1
            else
                activeProducts += 1
            end
        end
    end
    expectCount("Configured passes", activePasses, 8)
    expectCount("Configured products", activeProducts, 10)
end

print("EggReleaseCheck OK")
