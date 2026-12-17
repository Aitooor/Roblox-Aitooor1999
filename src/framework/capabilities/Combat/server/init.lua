--!strict
-- Combat (server): validates swing cooldowns, damages Enemies or PvP players in arc, applies knockback, fires Hit.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Hitbox = require(ReplicatedStorage.Framework.Capability.Combat.Hitbox)

local Combat = { Id = "Combat" }
local DEFINITION = { Folder = "Combat", Events = { "Swing", "Hit" }, Functions = {} }

local function getCharacterParts(player: Player): (BasePart?, Humanoid?)
    local char = player.Character
    if not char then
        return nil, nil
    end
    local root = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not root or not root:IsA("BasePart") or not hum or hum.Health <= 0 then
        return nil, nil
    end
    return root, hum
end

function Combat.Init(ctx: any): any
    local config = Hitbox.resolve(ctx.Config)
    local remotes = ctx.Remotes.server(DEFINITION)
    local swingEvent = remotes.Swing :: RemoteEvent
    local hitEvent = remotes.Hit :: RemoteEvent

    local lastSwing: { [Player]: number } = {}
    local connections: { RBXScriptConnection } = {}

    local api = {
        enemies = nil :: any,
        config = config,
        lastSwing = lastSwing,
        connections = connections,
        swingEvent = swingEvent,
        hitEvent = hitEvent,
    }

    table.insert(
        connections,
        Players.PlayerRemoving:Connect(function(player: Player)
            lastSwing[player] = nil
        end)
    )

    table.insert(
        connections,
        swingEvent.OnServerEvent:Connect(function(player: Player)
            local now = os.clock()
            if not Hitbox.canSwing(lastSwing[player], now, config.Cooldown) then
                return
            end

            local root = getCharacterParts(player)
            if not root then
                return
            end

            lastSwing[player] = now
            local origin = root.Position
            local forward = root.CFrame.LookVector

            local enemies = api.enemies
            if enemies and enemies.getActiveEnemies and enemies.damageEnemy then
                for _, enemy in ipairs(enemies.getActiveEnemies()) do
                    if enemy.alive and enemy.part then
                        local pos = enemy.part.Position
                        if Hitbox.inArc(origin, forward, pos, config.Range, config.ArcDegrees) then
                            enemies.damageEnemy(enemy.id, config.Damage, player)
                            if not enemy.part.Anchored then
                                local kb = Hitbox.knockbackVector(origin, pos, config.Knockback, config.KnockbackLift)
                                enemy.part.AssemblyLinearVelocity = Vector3.new(kb.X, kb.Y, kb.Z)
                            end
                            hitEvent:FireAllClients({
                                attacker = player.UserId,
                                targetType = "Enemy",
                                targetId = enemy.id,
                                position = pos,
                                damage = config.Damage,
                            })
                        end
                    end
                end
            end

            if config.PvpEnabled then
                for _, other in ipairs(Players:GetPlayers()) do
                    if other ~= player then
                        local otherRoot, otherHum = getCharacterParts(other)
                        if otherRoot and otherHum then
                            local pos = otherRoot.Position
                            if Hitbox.inArc(origin, forward, pos, config.Range, config.ArcDegrees) then
                                otherHum:TakeDamage(config.Damage)
                                local kb = Hitbox.knockbackVector(origin, pos, config.Knockback, config.KnockbackLift)
                                otherRoot.AssemblyLinearVelocity = Vector3.new(kb.X, kb.Y, kb.Z)
                                hitEvent:FireAllClients({
                                    attacker = player.UserId,
                                    targetType = "Player",
                                    targetId = other.UserId,
                                    position = pos,
                                    damage = config.Damage,
                                })
                            end
                        end
                    end
                end
            end
        end)
    )

    return api
end

function Combat.Start(ctx: any, api: any)
    api.enemies = ctx.get("Enemies")
end

function Combat.Destroy(_ctx: any, api: any)
    for _, conn in ipairs(api.connections) do
        conn:Disconnect()
    end
    api.connections = {}
    table.clear(api.lastSwing)
end

return Combat
