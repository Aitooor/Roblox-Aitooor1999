--!strict
-- Combat SwingProcessor (server): resolves enemy and PvP arc hits on validated player swings.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Hitbox = require(ReplicatedStorage.Framework.Capability.Combat.Hitbox)
local HitHelper = require(script.Parent.HitHelper)

local SwingProcessor = {}

local function processEnemyHits(player: Player, origin: Vector3, forward: Vector3, api: any)
    local enemies = api.enemies
    if not (enemies and enemies.getActiveEnemies and enemies.damageEnemy) then
        return
    end
    local config = api.config
    local hitEvent = api.hitEvent :: RemoteEvent
    for _, enemy in ipairs(enemies.getActiveEnemies()) do
        if enemy.alive and enemy.part then
            local pos = enemy.part.Position
            if Hitbox.inArc(origin, forward, pos, config.Range, config.ArcDegrees) then
                enemies.damageEnemy(enemy.id, config.Damage, player)
                if not enemy.part.Anchored then
                    HitHelper.applyKnockback(enemy.part, origin, pos, config)
                end
                HitHelper.fireHit(hitEvent, player, "Enemy", enemy.id, pos, config.Damage)
            end
        end
    end
end

local function processPvpHits(player: Player, origin: Vector3, forward: Vector3, api: any)
    local config = api.config
    if not config.PvpEnabled then
        return
    end
    local hitEvent = api.hitEvent :: RemoteEvent
    for _, other in ipairs(Players:GetPlayers()) do
        if other ~= player then
            local otherRoot, otherHum = HitHelper.getCharacterParts(other)
            if otherRoot and otherHum then
                local pos = otherRoot.Position
                if Hitbox.inArc(origin, forward, pos, config.Range, config.ArcDegrees) then
                    otherHum:TakeDamage(config.Damage)
                    HitHelper.applyKnockback(otherRoot, origin, pos, config)
                    HitHelper.fireHit(hitEvent, player, "Player", other.UserId, pos, config.Damage)
                end
            end
        end
    end
end

function SwingProcessor.processSwing(player: Player, api: any)
    local now = os.clock()
    if not Hitbox.canSwing(api.lastSwing[player], now, api.config.Cooldown) then
        return
    end

    local root = HitHelper.getCharacterParts(player)
    if not root then
        return
    end

    api.lastSwing[player] = now
    local origin = root.Position
    local forward = root.CFrame.LookVector

    processEnemyHits(player, origin, forward, api)
    processPvpHits(player, origin, forward, api)
end

return SwingProcessor
