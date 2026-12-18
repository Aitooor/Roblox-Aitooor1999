--!strict
-- CraftExecutor (Crafting/server): validates and executes recipe crafting transactions.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Recipes = require(ReplicatedStorage.Framework.Capability.Crafting.Recipes)

local CraftExecutor = {}

export type Deps = {
    recipes: { any },
    economy: any,
    readCounters: (player: Player) -> { [string]: number },
    push: (player: Player) -> (),
}

function CraftExecutor.new(deps: Deps)
    local inventory: any = nil

    local function setInventory(invApi: any)
        inventory = invApi
    end

    local function craft(player: Player, recipeId: any): (boolean, string?)
        if type(recipeId) ~= "string" then
            return false, "invalid recipe id"
        end
        local recipe = Recipes.find(deps.recipes, recipeId)
        if not recipe then
            return false, "unknown recipe"
        end

        local coins = deps.economy.get(player)
        local counters = deps.readCounters(player)
        local ok, reason = Recipes.canCraft(recipe, coins, counters)
        if not ok then
            return false, reason
        end

        if deps.economy.get(player) < recipe.CostCoins then
            return false, "not enough coins"
        end

        if recipe.CostCoins > 0 then
            deps.economy.add(player, -recipe.CostCoins, "craft")
        end

        if recipe.RewardItem and inventory and type(inventory.grant) == "function" then
            inventory.grant(player, recipe.RewardItem, 1)
        end

        if recipe.RewardCoins and recipe.RewardCoins > 0 then
            deps.economy.add(player, recipe.RewardCoins, "craft")
        end

        deps.push(player)
        return true, nil
    end

    return {
        craft = craft,
        setInventory = setInventory,
    }
end

return CraftExecutor
