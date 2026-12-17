--!strict
-- Pure Crafting recipe definitions and validation helpers: no Roblox APIs, deterministic, unit-tested.

local Recipes = {}

export type Recipe = {
    Id: string,
    Title: string,
    CostCoins: number,
    RewardCoins: number?,
    RewardItem: string?,
    RequiredCounter: string?,
    RequiredAmount: number?,
}

export type RecipeRow = {
    Id: string,
    Title: string,
    CostCoins: number,
    RewardCoins: number?,
    RewardItem: string?,
    RequiredCounter: string?,
    RequiredAmount: number?,
    Craftable: boolean,
    Reason: string?,
}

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

local function wholeNonNegative(value: any, fallback: number, label: string): number
    if value == nil then
        return fallback
    end
    if type(value) ~= "number" or value ~= value or value < 0 or value % 1 ~= 0 then
        error(`{label} must be a non-negative whole number`, 3)
    end
    return value
end

local function wholePositive(value: any, fallback: number, label: string): number
    if value == nil then
        return fallback
    end
    if type(value) ~= "number" or value ~= value or value < 1 or value % 1 ~= 0 then
        error(`{label} must be a positive whole number`, 3)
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
    local costCoins = wholeNonNegative(raw.CostCoins, 0, `recipe {raw.Id} CostCoins`)

    local rewardCoins: number? = nil
    if raw.RewardCoins ~= nil then
        rewardCoins = wholeNonNegative(raw.RewardCoins, 0, `recipe {raw.Id} RewardCoins`)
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
        requiredAmount = wholePositive(raw.RequiredAmount, 1, `recipe {raw.Id} RequiredAmount`)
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

function Recipes.normalise(config: any?): { Recipe }
    local rawList: any = nil
    if type(config) == "table" and type(config.Crafting) == "table" then
        rawList = config.Crafting.Recipes
    end

    local source: { any } = if type(rawList) == "table" then rawList else Recipes.DEFAULTS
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

function Recipes.find(recipes: { Recipe }, id: string): Recipe?
    for _, recipe in ipairs(recipes) do
        if recipe.Id == id then
            return recipe
        end
    end
    return nil
end

function Recipes.canCraft(recipe: Recipe, coins: number, counters: { [string]: number }?): (boolean, string?)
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

function Recipes.listRecipes(recipes: { Recipe }, coins: number, counters: { [string]: number }?): { RecipeRow }
    local rows: { RecipeRow } = {}
    for _, recipe in ipairs(recipes) do
        local craftable, reason = Recipes.canCraft(recipe, coins, counters)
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

return Recipes
