--!strict
-- Pure Crafting recipe definitions and validation helpers: no Roblox APIs, deterministic, unit-tested.

local RecipeTypes = require("./RecipeTypes")
local RecipesCraft = require("./RecipesCraft")
local RecipesValidate = require("./RecipesValidate")

local Recipes = {}

export type Recipe = RecipeTypes.Recipe
export type RecipeRow = RecipeTypes.RecipeRow

Recipes.DEFAULTS = {
    {
        Id = "iron_sword",
        Title = "Iron Sword",
        CostCoins = 50,
        RewardItem = "iron_sword",
    },
    {
        Id = "gold_ingot",
        Title = "Gold Ingot",
        CostCoins = 25,
        RewardCoins = 40,
    },
    {
        Id = "veteran_charm",
        Title = "Veteran Charm",
        CostCoins = 100,
        RewardItem = "veteran_charm",
        RequiredCounter = "Kills",
        RequiredAmount = 5,
    },
} :: { Recipe }

function Recipes.normalise(config: any?): { Recipe }
    return RecipesValidate.normalise(config, Recipes.DEFAULTS)
end

function Recipes.find(recipes: { Recipe }, id: string): Recipe?
    return RecipesCraft.find(recipes, id)
end

function Recipes.canCraft(recipe: Recipe, coins: number, counters: { [string]: number }?): (boolean, string?)
    return RecipesCraft.canCraft(recipe, coins, counters)
end

function Recipes.listRecipes(recipes: { Recipe }, coins: number, counters: { [string]: number }?): { RecipeRow }
    return RecipesCraft.listRecipes(recipes, coins, counters)
end

return Recipes
