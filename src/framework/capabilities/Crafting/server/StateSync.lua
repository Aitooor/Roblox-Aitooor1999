--!strict
-- StateSync (Crafting/server): computes player crafting counters/payloads and pushes deduplicated state.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Recipes = require(ReplicatedStorage.Framework.Capability.Crafting.Recipes)

local StateSync = {}

export type Deps = {
    recipes: { any },
    persistence: any,
    economy: any,
    stateEvent: RemoteEvent,
}

function StateSync.new(deps: Deps)
    local sent: { [Player]: string } = {}
    local progress: any = nil

    local function readCounters(player: Player): { [string]: number }
        local counters: { [string]: number } = {}
        local stats = deps.persistence.get(player).stats or {}
        for _, recipe in ipairs(deps.recipes) do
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
        local coins = deps.economy.get(player)
        local counters = readCounters(player)
        local rows = Recipes.listRecipes(deps.recipes, coins, counters)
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
        deps.stateEvent:FireClient(player, payload)
    end

    local function clear(player: Player)
        sent[player] = nil
    end

    local function setProgress(progApi: any)
        progress = progApi
    end

    return {
        readCounters = readCounters,
        push = push,
        clear = clear,
        setProgress = setProgress,
    }
end

return StateSync
