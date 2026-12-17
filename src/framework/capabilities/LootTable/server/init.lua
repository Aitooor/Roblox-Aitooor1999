--!strict
-- LootTable (server): spawns world loot crates, handles crate opens, and awards coins via Economy.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Drops = require(ReplicatedStorage.Framework.Capability.LootTable.Drops)
local CrateSpawner = require(script.CrateSpawner)

local LootTable = { Id = "LootTable" }
local DEFINITION = { Folder = "LootTable", Events = { "State" }, Functions = { "Open" } }

local CRATE_COUNT = 4
local CRATE_RADIUS = 24
local RESPAWN_SECONDS = 8

function LootTable.Init(ctx: any): any
    local economy = ctx.get("Economy")
    local tiers = Drops.tiersOf(ctx.Config)
    local percentages = Drops.percentages(tiers)

    local remotes = ctx.Remotes.server(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local openFunction = remotes.Open :: RemoteFunction
    local connections: { RBXScriptConnection } = {}
    local lastDrop: { [Player]: any } = {}

    local function push(player: Player)
        if not player:IsDescendantOf(Players) then
            return
        end
        stateEvent:FireClient(player, {
            Tiers = percentages,
            LastDrop = lastDrop[player],
        })
    end

    local function grantDrop(player: Player, reason: string): Drops.Tier
        local tier = Drops.roll(tiers, math.random())
        economy.add(player, tier.Coins, reason)
        lastDrop[player] = { Rarity = tier.Rarity, Coins = tier.Coins }
        push(player)
        return tier
    end

    local spawner = CrateSpawner.spawn(CRATE_COUNT, CRATE_RADIUS, RESPAWN_SECONDS, function(player: Player)
        grantDrop(player, "loot_crate_touch")
    end)

    openFunction.OnServerInvoke = function(player: Player): (boolean, any)
        local tier = grantDrop(player, "loot_crate_open")
        return true, { Rarity = tier.Rarity, Coins = tier.Coins }
    end

    table.insert(connections, Players.PlayerAdded:Connect(push))
    table.insert(
        connections,
        Players.PlayerRemoving:Connect(function(player: Player)
            lastDrop[player] = nil
        end)
    )
    for _, player in ipairs(Players:GetPlayers()) do
        push(player)
    end

    return {
        roll = function(): Drops.Tier
            return Drops.roll(tiers, math.random())
        end,
        Destroy = function()
            spawner.destroyAll()
            for _, conn in ipairs(connections) do
                conn:Disconnect()
            end
            table.clear(connections)
        end,
    }
end

return LootTable
