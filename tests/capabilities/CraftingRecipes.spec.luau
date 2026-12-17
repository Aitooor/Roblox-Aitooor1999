--!strict
-- Run headless: luau tests/capabilities/CraftingRecipes.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Recipes = require("../../src/framework/capabilities/Crafting/shared/Recipes")

local defaults = Recipes.normalise(nil)
Assert.equal(#defaults, 3, "default crafting catalog has three recipes")
Assert.notNil(Recipes.find(defaults, "iron_sword"), "includes iron_sword recipe")
Assert.notNil(Recipes.find(defaults, "gold_ingot"), "includes gold_ingot recipe")
Assert.notNil(Recipes.find(defaults, "veteran_charm"), "includes veteran_charm recipe")

local sword = Recipes.find(defaults, "iron_sword") :: Recipes.Recipe
local okPoor, reasonPoor = Recipes.canCraft(sword, 10, nil)
Assert.equal(okPoor, false, "cannot craft without enough coins")
Assert.equal(reasonPoor, "not enough coins", "reports coin shortage reason")

local okRich, reasonRich = Recipes.canCraft(sword, 50, nil)
Assert.isTrue(okRich, "can craft at exact coin cost")
Assert.equal(reasonRich, nil, "no reason when craftable")

local charm = Recipes.find(defaults, "veteran_charm") :: Recipes.Recipe
local okLowKills, reasonLowKills = Recipes.canCraft(charm, 500, { Kills = 2 })
Assert.equal(okLowKills, false, "cannot craft when counter requirement is unmet")
Assert.equal(reasonLowKills, "requires 5 Kills", "reports counter requirement reason")

local okReady, _ = Recipes.canCraft(charm, 500, { Kills = 5 })
Assert.isTrue(okReady, "can craft when coins and counter requirements are met")

local rows = Recipes.listRecipes(defaults, 50, { Kills = 0 })
Assert.equal(#rows, 3, "listRecipes returns one row per recipe")
Assert.isTrue(rows[1].Craftable, "iron_sword is craftable with 50 coins")
Assert.isTrue(rows[2].Craftable, "gold_ingot is craftable with 50 coins")
Assert.equal(rows[3].Craftable, false, "veteran_charm is not craftable with 50 coins")

local custom = Recipes.normalise({
    Crafting = {
        Recipes = {
            {
                Id = "elixir",
                Title = "Elixir",
                CostCoins = 15,
                RewardCoins = 30,
                RequiredCounter = "Orbs",
                RequiredAmount = 3,
            },
        },
    },
})
Assert.equal(#custom, 1, "custom recipes override defaults")
Assert.equal(custom[1].RewardCoins, 30, "custom RewardCoins is preserved")
Assert.equal(custom[1].RequiredCounter, "Orbs", "custom RequiredCounter is preserved")

local function rejects(value: any): boolean
    local ok = pcall(function()
        Recipes.normalise(value)
    end)
    return not ok
end

Assert.isTrue(rejects({ Crafting = { Recipes = { { Id = "bad", CostCoins = -5 } } } }), "rejects negative CostCoins")
Assert.isTrue(
    rejects({ Crafting = { Recipes = { { Id = "bad", CostCoins = 10, RequiredAmount = 2 } } } }),
    "rejects RequiredAmount without RequiredCounter"
)
Assert.isTrue(
    rejects({
        Crafting = {
            Recipes = {
                { Id = "dup", CostCoins = 10 },
                { Id = "dup", CostCoins = 20 },
            },
        },
    }),
    "rejects duplicate recipe ids"
)

print("Crafting/Recipes tests passed")
