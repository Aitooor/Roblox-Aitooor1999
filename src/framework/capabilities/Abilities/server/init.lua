--!strict
-- Abilities (server): validates Cast remote cooldowns and applies Dash, Shockwave, and Heal.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Cooldown = require(ReplicatedStorage.Framework.Capability.Abilities.Cooldown)

local Abilities = { Id = "Abilities" }
local DEFINITION = { Folder = "Abilities", Events = { "Cast", "State" }, Functions = {} }

local DASH_SPEED = 85
local DASH_LIFT = 12
local SHOCKWAVE_RADIUS = 24
local SHOCKWAVE_DAMAGE = 45

local function applyDash(player: Player): boolean
    local char = player.Character
    local root = if char then char:FindFirstChild("HumanoidRootPart") else nil
    local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
    if not root or not root:IsA("BasePart") or not hum or hum.Health <= 0 then
        return false
    end
    local look = root.CFrame.LookVector
    local flat = Vector3.new(look.X, 0, look.Z)
    local dir = if flat.Magnitude > 0.01 then flat.Unit else Vector3.new(0, 0, -1)
    root.AssemblyLinearVelocity = dir * DASH_SPEED + Vector3.new(0, DASH_LIFT, 0)
    return true
end

local function applyShockwave(player: Player, enemies: any): boolean
    local char = player.Character
    local root = if char then char:FindFirstChild("HumanoidRootPart") else nil
    local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
    if not root or not root:IsA("BasePart") or not hum or hum.Health <= 0 then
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

local function applyHeal(player: Player): boolean
    local char = player.Character
    local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
    if not hum or hum.Health <= 0 then
        return false
    end
    local healAmount = math.max(30, math.round(hum.MaxHealth * 0.35))
    hum.Health = math.min(hum.MaxHealth, hum.Health + healAmount)
    return true
end

function Abilities.Init(ctx: any): any
    local remotes = ctx.Remotes.server(DEFINITION)
    local castEvent = remotes.Cast :: RemoteEvent
    local stateEvent = remotes.State :: RemoteEvent

    local trackers: { [Player]: Cooldown.Tracker } = {}
    local connections: { RBXScriptConnection } = {}

    local api = {
        enemies = nil :: any,
        trackers = trackers,
        connections = connections,
        castEvent = castEvent,
        stateEvent = stateEvent,
    }

    local function trackerFor(player: Player): Cooldown.Tracker
        local tracker = trackers[player]
        if not tracker then
            tracker = Cooldown.new()
            trackers[player] = tracker
        end
        return tracker
    end

    table.insert(
        connections,
        Players.PlayerRemoving:Connect(function(player: Player)
            trackers[player] = nil
        end)
    )

    table.insert(
        connections,
        castEvent.OnServerEvent:Connect(function(player: Player, abilityId: any)
            if not Cooldown.isValid(abilityId) then
                return
            end
            local id = abilityId :: Cooldown.AbilityId
            local now = os.clock()
            local tracker = trackerFor(player)
            if not Cooldown.canCast(tracker, id, now) then
                return
            end

            local executed = false
            if id == "Dash" then
                executed = applyDash(player)
            elseif id == "Shockwave" then
                executed = applyShockwave(player, api.enemies)
            elseif id == "Heal" then
                executed = applyHeal(player)
            end

            if executed then
                Cooldown.recordCast(tracker, id, now)
                stateEvent:FireClient(player, {
                    id = id,
                    cooldown = Cooldown.duration(id),
                })
            end
        end)
    )

    return api
end

function Abilities.Start(ctx: any, api: any)
    api.enemies = ctx.get("Enemies")
end

function Abilities.Destroy(_ctx: any, api: any)
    for _, conn in ipairs(api.connections) do
        conn:Disconnect()
    end
    api.connections = {}
    table.clear(api.trackers)
end

return Abilities
