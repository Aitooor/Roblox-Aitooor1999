--!strict
-- Pure Crafting recipe lookup and eligibility evaluation helpers: no Roblox APIs, deterministic.

local RecipeTypes = require("./RecipeTypes")

export type Recipe = RecipeTypes.Recipe
export type RecipeRow = RecipeTypes.RecipeRow

local RecipesCraft = {}

function RecipesCraft.find(recipes: { Recipe }, id: string): Recipe?
    for _, recipe in ipairs(recipes) do
        if recipe.Id == id then
            return recipe
        end
    end
    return nil
end

function RecipesCraft.canCraft(recipe: Recipe, coins: number, counters: { [string]: number }?): (boolean, string?)
    if type(coins) ~= "number" or coins ~= coins or coins < recipe.CostCoins then
        return false, "not enough coins"
    end

    if recipe.RequiredCounter and recipe.RequiredAmount then
        local current = if counters then (counters[recipe.RequiredCounter] or 0) else 0
        if current < recipe.RequiredAmount then
            return false, `requires {recipe.RequiredAmount} {recipe.RequiredCounter}`
        end
    end

    return true, nil
end

function RecipesCraft.listRecipes(recipes: { Recipe }, coins: number, counters: { [string]: number }?): { RecipeRow }
    local rows: { RecipeRow } = {}
    for _, recipe in ipairs(recipes) do
        local craftable, reason = RecipesCraft.canCraft(recipe, coins, counters)
        table.insert(rows, {
            Id = recipe.Id,
            Title = recipe.Title,
            CostCoins = recipe.CostCoins,
            RewardCoins = recipe.RewardCoins,
            RewardItem = recipe.RewardItem,
            RequiredCounter = recipe.RequiredCounter,
            RequiredAmount = recipe.RequiredAmount,
            Craftable = craftable,
            Reason = reason,
        })
    end
    return rows
end

return RecipesCraft
