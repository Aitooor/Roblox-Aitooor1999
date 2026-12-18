--!strict
-- Crafting (server): deducts coins via Economy, optionally checks Progress counters,
-- grants items via Inventory (fetched lazily in Start) or coins via Economy.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Recipes = require(ReplicatedStorage.Framework.Capability.Crafting.Recipes)
local StateSync = require(script.StateSync)
local CraftExecutor = require(script.CraftExecutor)

local Crafting = { Id = "Crafting" }
local DEFINITION = { Folder = "Crafting", Events = { "State" }, Functions = { "Craft" } }

function Crafting.Init(ctx: any): any
    local persistence = ctx.get("Persistence")
    local economy = ctx.get("Economy")
    local recipes = Recipes.normalise(ctx.Config)

    local remotes = ctx.Remotes.server(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local craftFunction = remotes.Craft :: RemoteFunction

    local state = StateSync.new({
        recipes = recipes,
        persistence = persistence,
        economy = economy,
        stateEvent = stateEvent,
    })

    local executor = CraftExecutor.new({
        recipes = recipes,
        economy = economy,
        readCounters = state.readCounters,
        push = state.push,
    })

    craftFunction.OnServerInvoke = function(player: Player, recipeId: any): (boolean, string?)
        return executor.craft(player, recipeId)
    end

    local removingConn = Players.PlayerRemoving:Connect(function(player: Player)
        state.clear(player)
    end)

    return {
        recipes = recipes,
        craft = executor.craft,
        push = state.push,
        persistence = persistence,
        economy = economy,
        setCollaborators = function(invApi: any, progApi: any)
            executor.setInventory(invApi)
            state.setProgress(progApi)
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
