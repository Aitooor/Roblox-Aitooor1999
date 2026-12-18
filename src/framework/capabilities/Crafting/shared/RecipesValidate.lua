--!strict
-- Pure Crafting recipe normalisation and validation helpers: no Roblox APIs, deterministic.

local RecipeTypes = require("./RecipeTypes")

export type Recipe = RecipeTypes.Recipe

local RecipesValidate = {}

local function wholeNumber(value: any, fallback: number, minValue: number, kind: string, label: string): number
    if value == nil then
        return fallback
    end
    if type(value) ~= "number" or value ~= value or value < minValue or value % 1 ~= 0 then
        error(`{label} must be a {kind} whole number`, 3)
    end
    return value
end

local function normaliseRecipe(raw: any): Recipe
    if type(raw) ~= "table" then
        error("crafting recipe must be a table", 3)
    end
    if type(raw.Id) ~= "string" or raw.Id == "" then
        error("crafting recipe Id must be a non-empty string", 3)
    end

    local title = if type(raw.Title) == "string" and raw.Title ~= "" then raw.Title else raw.Id
    local costCoins = wholeNumber(raw.CostCoins, 0, 0, "non-negative", `recipe {raw.Id} CostCoins`)

    local rewardCoins: number? = nil
    if raw.RewardCoins ~= nil then
        rewardCoins = wholeNumber(raw.RewardCoins, 0, 0, "non-negative", `recipe {raw.Id} RewardCoins`)
    end

    local rewardItem: string? = nil
    if raw.RewardItem ~= nil then
        if type(raw.RewardItem) ~= "string" or raw.RewardItem == "" then
            error(`recipe {raw.Id} RewardItem must be a non-empty string`, 3)
        end
        rewardItem = raw.RewardItem
    end

    local requiredCounter: string? = nil
    local requiredAmount: number? = nil
    if raw.RequiredCounter ~= nil then
        if type(raw.RequiredCounter) ~= "string" or raw.RequiredCounter == "" or raw.RequiredCounter == "coins" then
            error(`recipe {raw.Id} RequiredCounter must be a non-empty non-coins counter`, 3)
        end
        requiredCounter = raw.RequiredCounter
        requiredAmount = wholeNumber(raw.RequiredAmount, 1, 1, "positive", `recipe {raw.Id} RequiredAmount`)
    elseif raw.RequiredAmount ~= nil then
        error(`recipe {raw.Id} RequiredAmount requires RequiredCounter`, 3)
    end

    return {
        Id = raw.Id,
        Title = title,
        CostCoins = costCoins,
        RewardCoins = rewardCoins,
        RewardItem = rewardItem,
        RequiredCounter = requiredCounter,
        RequiredAmount = requiredAmount,
    }
end

function RecipesValidate.normalise(config: any?, defaults: { Recipe }): { Recipe }
    local rawList: any = nil
    if type(config) == "table" and type(config.Crafting) == "table" then
        rawList = config.Crafting.Recipes
    end

    local source: { any } = if type(rawList) == "table" then rawList else defaults
    local seen: { [string]: boolean } = {}
    local out: { Recipe } = {}

    for _, raw in ipairs(source) do
        local recipe = normaliseRecipe(raw)
        if seen[recipe.Id] then
            error(`duplicate crafting recipe Id: {recipe.Id}`, 2)
        end
        seen[recipe.Id] = true
        table.insert(out, recipe)
    end

    return out
end

return RecipesValidate
