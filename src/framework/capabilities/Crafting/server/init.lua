--!strict
-- Crafting (server): deducts coins via Economy, optionally checks Progress counters,
-- grants items via Inventory (fetched lazily in Start) or coins via Economy.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Recipes = require(ReplicatedStorage.Framework.Capability.Crafting.Recipes)

local Crafting = { Id = "Crafting" }
local DEFINITION = { Folder = "Crafting", Events = { "State" }, Functions = { "Craft" } }

function Crafting.Init(ctx: any): any
    local persistence = ctx.get("Persistence")
    local economy = ctx.get("Economy")
    local recipes = Recipes.normalise(ctx.Config)

    local remotes = ctx.Remotes.server(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local craftFunction = remotes.Craft :: RemoteFunction

    local sent: { [Player]: string } = {}
    local inventory: any = nil
    local progress: any = nil

    local function readCounters(player: Player): { [string]: number }
        local counters: { [string]: number } = {}
        local stats = persistence.get(player).stats or {}
        for _, recipe in ipairs(recipes) do
            local key = recipe.RequiredCounter
            if key and counters[key] == nil then
                if progress and type(progress.get) == "function" then
                    counters[key] = progress.get(player, key)
                else
                    counters[key] = stats[key] or 0
                end
            end
        end
        return counters
    end

    local function buildPayload(player: Player): (string, { [string]: any })
        local coins = economy.get(player)
        local counters = readCounters(player)
        local rows = Recipes.listRecipes(recipes, coins, counters)
        local parts: { string } = {}
        for _, row in ipairs(rows) do
            table.insert(parts, `{row.Id}={tostring(row.Craftable)}`)
        end
        return `{coins}|{table.concat(parts, ",")}`, { Coins = coins, Recipes = rows }
    end

    local function push(player: Player)
        local signature, payload = buildPayload(player)
        if sent[player] == signature then
            return
        end
        sent[player] = signature
        stateEvent:FireClient(player, payload)
    end

    local function craft(player: Player, recipeId: any): (boolean, string?)
        if type(recipeId) ~= "string" then
            return false, "invalid recipe id"
        end
        local recipe = Recipes.find(recipes, recipeId)
        if not recipe then
            return false, "unknown recipe"
        end

        local coins = economy.get(player)
        local counters = readCounters(player)
        local ok, reason = Recipes.canCraft(recipe, coins, counters)
        if not ok then
            return false, reason
        end

        if economy.get(player) < recipe.CostCoins then
            return false, "not enough coins"
        end

        if recipe.CostCoins > 0 then
            economy.add(player, -recipe.CostCoins, "craft")
        end

        if recipe.RewardItem and inventory and type(inventory.grant) == "function" then
            inventory.grant(player, recipe.RewardItem, 1)
        end

        if recipe.RewardCoins and recipe.RewardCoins > 0 then
            economy.add(player, recipe.RewardCoins, "craft")
        end

        push(player)
        return true, nil
    end

    craftFunction.OnServerInvoke = function(player: Player, recipeId: any): (boolean, string?)
        return craft(player, recipeId)
    end

    local removingConn = Players.PlayerRemoving:Connect(function(player: Player)
        sent[player] = nil
    end)

    return {
        recipes = recipes,
        craft = craft,
        push = push,
        persistence = persistence,
        economy = economy,
        setCollaborators = function(invApi: any, progApi: any)
            inventory = invApi
            progress = progApi
        end,
        connections = { removingConn } :: { any },
    }
end

function Crafting.Start(ctx: any, api: any)
    local inventory = ctx.get("Inventory")
    local progress = ctx.get("Progress")
    api.setCollaborators(inventory, progress)

    local loadedConn = api.persistence.loaded:connect(function(player: Player)
        api.push(player)
    end)
    local economyConn = api.economy.changed:connect(function(player: Player)
        api.push(player)
    end)

    table.insert(api.connections, loadedConn)
    table.insert(api.connections, economyConn)

    if progress and progress.changed then
        local progressConn = progress.changed:connect(function(player: Player)
            api.push(player)
        end)
        table.insert(api.connections, progressConn)
    end

    for _, player in ipairs(Players:GetPlayers()) do
        api.push(player)
    end
end

function Crafting.Destroy(_ctx: any, api: any)
    for _, conn in ipairs(api.connections) do
        if type(conn.Disconnect) == "function" then
            conn:Disconnect()
        elseif type(conn.disconnect) == "function" then
            conn:disconnect()
        end
    end
    table.clear(api.connections)
end

return Crafting
