--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Path = require(ReplicatedStorage.Framework.Capability.TowerDefense.Path)
local Types = require(script.Parent.Types)

local Push = {}

local function buildCatalogPayload(): { any }
    local list: { any } = {}
    for _, id in ipairs(Path.TowerOrder) do
        local def = Path.getTower(id)
        if def then
            table.insert(list, {
                Id = def.Id,
                Name = def.Name,
                Cost = def.Cost,
                Range = def.Range,
                Damage = def.Damage,
                Rate = def.Rate,
            })
        end
    end
    return list
end

local function occupiedCount(state: Types.State): number
    local count = 0
    for _ in pairs(state.occupied) do
        count += 1
    end
    return count
end

function Push.player(state: Types.State, player: Player)
    state.stateEvent:FireClient(player, {
        Coins = state.economy.get(player),
        Wave = state.wave,
        OccupiedCount = occupiedCount(state),
        TotalPads = #Path.TowerPads,
        Towers = buildCatalogPayload(),
    })
end

function Push.all(state: Types.State)
    for _, player in ipairs(Players:GetPlayers()) do
        Push.player(state, player)
    end
end

return Push
