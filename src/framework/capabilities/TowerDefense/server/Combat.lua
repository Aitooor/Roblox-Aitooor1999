--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Path = require(ReplicatedStorage.Framework.Capability.TowerDefense.Path)
local Types = require(script.Parent.Types)
local Vec = require(script.Parent.Vec)

local Combat = {}

local function awardKill(state: Types.State, owner: Player?, reward: number)
    if owner and owner.Parent == Players then
        state.economy.add(owner, reward, "td_kill")
        state.progress.add(owner, "td_kills", 1)
        return
    end
    for _, player in ipairs(Players:GetPlayers()) do
        state.economy.add(player, reward, "td_kill")
        state.progress.add(player, "td_kills", 1)
    end
end

local function findNearest(state: Types.State, entry: Types.ActiveTower): Types.ActiveEnemy?
    local towerPos = Vec.fromVector3(entry.part.Position)
    local nearest: Types.ActiveEnemy? = nil
    local bestDist = entry.tower.Range
    for _, enemy in ipairs(state.enemies) do
        if enemy.alive then
            local d = Path.distance(towerPos, Vec.fromVector3(enemy.part.Position))
            if d <= bestDist then
                bestDist = d
                nearest = enemy
            end
        end
    end
    return nearest
end

function Combat.fire(state: Types.State, dt: number)
    for _, entry in pairs(state.occupied) do
        entry.cooldown = math.max(0, entry.cooldown - dt)
        if entry.cooldown <= 0 and #state.enemies > 0 then
            local nearest = findNearest(state, entry)
            if nearest then
                entry.cooldown = 1 / math.max(0.1, entry.tower.Rate)
                nearest.hp -= entry.tower.Damage
                if nearest.hp <= 0 then
                    nearest.alive = false
                    nearest.part:Destroy()
                    awardKill(state, entry.owner, nearest.reward)
                end
            end
        end
    end
end

return Combat
