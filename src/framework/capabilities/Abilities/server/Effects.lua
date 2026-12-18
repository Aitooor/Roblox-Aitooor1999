--!strict
-- Abilities/server/Effects: executes Dash, Shockwave, and Heal ability effects.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Cooldown = require(ReplicatedStorage.Framework.Capability.Abilities.Cooldown)

local Effects = {}

local DASH_SPEED = 85
local DASH_LIFT = 12
local SHOCKWAVE_RADIUS = 24
local SHOCKWAVE_DAMAGE = 45

local function getAliveHumanoid(player: Player): Humanoid?
    local char = player.Character
    local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
    if not hum or hum.Health <= 0 then
        return nil
    end
    return hum
end

local function getAliveRoot(player: Player): BasePart?
    local hum = getAliveHumanoid(player)
    if not hum then
        return nil
    end
    local char = player.Character
    local root = if char then char:FindFirstChild("HumanoidRootPart") else nil
    if not root or not root:IsA("BasePart") then
        return nil
    end
    return root
end

function Effects.applyDash(player: Player): boolean
    local root = getAliveRoot(player)
    if not root then
        return false
    end
    local look = root.CFrame.LookVector
    local flat = Vector3.new(look.X, 0, look.Z)
    local dir = if flat.Magnitude > 0.01 then flat.Unit else Vector3.new(0, 0, -1)
    root.AssemblyLinearVelocity = dir * DASH_SPEED + Vector3.new(0, DASH_LIFT, 0)
    return true
end

function Effects.applyShockwave(player: Player, enemies: any): boolean
    local root = getAliveRoot(player)
    if not root then
        return false
    end
    if enemies and enemies.getActiveEnemies and enemies.damageEnemy then
        local origin = root.Position
        for _, enemy in ipairs(enemies.getActiveEnemies()) do
            if enemy.alive and enemy.part and (enemy.part.Position - origin).Magnitude <= SHOCKWAVE_RADIUS then
                enemies.damageEnemy(enemy.id, SHOCKWAVE_DAMAGE, player)
            end
        end
    end
    return true
end

function Effects.applyHeal(player: Player): boolean
    local hum = getAliveHumanoid(player)
    if not hum then
        return false
    end
    local healAmount = math.max(30, math.round(hum.MaxHealth * 0.35))
    hum.Health = math.min(hum.MaxHealth, hum.Health + healAmount)
    return true
end

function Effects.execute(id: Cooldown.AbilityId, player: Player, enemies: any): boolean
    if id == "Dash" then
        return Effects.applyDash(player)
    elseif id == "Shockwave" then
        return Effects.applyShockwave(player, enemies)
    elseif id == "Heal" then
        return Effects.applyHeal(player)
    end
    return false
end

return Effects
