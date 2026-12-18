--!strict
-- PlayerFire: evaluates player readiness, targeting, upgrades, and volley firing.

local PlayersService = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Targeting = require(ReplicatedStorage.Framework.Capability.AutoAttack.Targeting)
local Projectiles = require(script.Parent.Projectiles)

local PlayerFire = {}

local function readLevel(progress: any, player: Player, counter: string): number
    if not progress then
        return 0
    end
    return progress.get(player, counter)
end

local function buildTargets(activeList: { any }): { Targeting.Target }
    local targets: { Targeting.Target } = {}
    for _, enemy in ipairs(activeList) do
        local p = enemy.part.Position
        table.insert(targets, { id = enemy.id, X = p.X, Y = p.Y, Z = p.Z })
    end
    return targets
end

local function fireVolley(
    player: Player,
    origin: Vector3,
    target: Targeting.Target,
    progress: any,
    settings: Targeting.Settings,
    folder: Folder,
    nextShotAt: { [Player]: number },
    projectiles: { Projectiles.Projectile },
    now: number
)
    local speedLvl = readLevel(progress, player, "upgrade_AttackSpeed")
    local dmgLvl = readLevel(progress, player, "upgrade_Damage")
    local multiLvl = readLevel(progress, player, "upgrade_Multishot")

    local interval =
        math.max(settings.MinIntervalSeconds, settings.FireIntervalSeconds - speedLvl * settings.SpeedPerLevel)
    nextShotAt[player] = now + interval

    local damage = settings.BaseDamage + dmgLvl * settings.DamagePerLevel
    local shotCount = 1 + math.min(4, multiLvl)
    local baseDir = Vector3.new(target.X - origin.X, 0, target.Z - origin.Z)
    if baseDir.Magnitude <= 0.01 then
        return
    end

    baseDir = baseDir.Unit
    for _, angle in ipairs(Targeting.spreadAngles(shotCount, 0.28)) do
        local rotated = (CFrame.Angles(0, angle, 0) * baseDir).Unit
        local spawnPos = origin + Vector3.new(0, 0.5, 0) + rotated * 2.0
        table.insert(projectiles, Projectiles.spawn(folder, spawnPos, rotated, target.id, damage, player))
    end
end

function PlayerFire.stepAll(
    enemies: any,
    progress: any,
    settings: Targeting.Settings,
    folder: Folder,
    nextShotAt: { [Player]: number },
    projectiles: { Projectiles.Projectile },
    now: number
)
    local activeList = enemies.getActiveEnemies()
    if #activeList == 0 then
        return
    end

    local targets = buildTargets(activeList)
    for _, player in ipairs(PlayersService:GetPlayers()) do
        local char = player.Character
        local root = if char then char:FindFirstChild("HumanoidRootPart") else nil
        local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
        if root and root:IsA("BasePart") and hum and hum.Health > 0 then
            local standingStill = (not settings.StandStillRequired) or root.AssemblyLinearVelocity.Magnitude < 2.0
            if standingStill and (nextShotAt[player] or 0) <= now then
                local origin = root.Position
                local target =
                    Targeting.pickNearest({ X = origin.X, Y = origin.Y, Z = origin.Z }, targets, settings.Range)
                if target then
                    fireVolley(player, origin, target, progress, settings, folder, nextShotAt, projectiles, now)
                end
            end
        end
    end
end

return PlayerFire
