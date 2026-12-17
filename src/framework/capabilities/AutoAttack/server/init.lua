--!strict
-- AutoAttack (server): Archero-style server-authoritative auto-archer loop.

local PlayersService = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Targeting = require(ReplicatedStorage.Framework.Capability.AutoAttack.Targeting)

local AutoAttack = { Id = "AutoAttack" }

type Projectile = {
    part: BasePart,
    targetId: number,
    direction: Vector3,
    damage: number,
    owner: Player,
    remaining: number,
}

local function spawnProjectile(
    folder: Folder,
    origin: Vector3,
    direction: Vector3,
    targetId: number,
    damage: number,
    owner: Player
): Projectile
    local bolt = Instance.new("Part")
    bolt.Name = "ArrowBolt"
    bolt.Size = Vector3.new(0.45, 0.45, 2.4)
    bolt.Material = Enum.Material.Neon
    bolt.Color = Color3.fromRGB(255, 214, 72)
    bolt.Anchored = true
    bolt.CanCollide = false
    bolt.CFrame = CFrame.lookAt(origin, origin + direction)
    bolt.Parent = folder

    local a0 = Instance.new("Attachment")
    a0.Position = Vector3.new(0, 0.18, 1.0)
    a0.Parent = bolt
    local a1 = Instance.new("Attachment")
    a1.Position = Vector3.new(0, -0.18, 1.0)
    a1.Parent = bolt

    local trail = Instance.new("Trail")
    trail.Attachment0 = a0
    trail.Attachment1 = a1
    trail.Lifetime = 0.18
    trail.Color = ColorSequence.new(Color3.fromRGB(255, 232, 120), Color3.fromRGB(255, 110, 72))
    trail.Transparency = NumberSequence.new(0.1, 1)
    trail.Parent = bolt

    return {
        part = bolt,
        targetId = targetId,
        direction = direction,
        damage = damage,
        owner = owner,
        remaining = 1.4,
    }
end

function AutoAttack.Init(ctx: any): any
    local settings = Targeting.resolve(ctx.Config)
    local folder = Instance.new("Folder")
    folder.Name = "Projectiles"
    folder.Parent = Workspace

    return {
        settings = settings,
        folder = folder,
        running = true,
        connection = nil :: RBXScriptConnection?,
    }
end

function AutoAttack.Start(ctx: any, api: any)
    local enemies = ctx.get("Enemies")
    local progress = ctx.get("Progress")
    if not enemies then
        return
    end

    local settings: Targeting.Settings = api.settings
    local nextShotAt: { [Player]: number } = {}
    local projectiles: { Projectile } = {}

    local function readLevel(player: Player, counter: string): number
        if not progress then
            return 0
        end
        return progress.get(player, counter)
    end

    api.connection = RunService.Heartbeat:Connect(function(dt: number)
        if not api.running then
            return
        end
        local now = os.clock()

        for index = #projectiles, 1, -1 do
            local proj = projectiles[index]
            proj.remaining -= dt
            local nextPos = proj.part.Position + proj.direction * settings.ProjectileSpeed * dt
            proj.part.CFrame = CFrame.lookAt(nextPos, nextPos + proj.direction)

            local hit = false
            for _, enemy in ipairs(enemies.getActiveEnemies()) do
                if (enemy.part.Position - nextPos).Magnitude <= 3.0 then
                    enemies.damageEnemy(enemy.id, proj.damage, proj.owner)
                    hit = true
                    break
                end
            end

            if hit or proj.remaining <= 0 then
                proj.part:Destroy()
                table.remove(projectiles, index)
            end
        end

        local activeList = enemies.getActiveEnemies()
        if #activeList == 0 then
            return
        end

        local targets: { Targeting.Target } = {}
        for _, enemy in ipairs(activeList) do
            local p = enemy.part.Position
            table.insert(targets, { id = enemy.id, X = p.X, Y = p.Y, Z = p.Z })
        end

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
                        local speedLvl = readLevel(player, "upgrade_AttackSpeed")
                        local dmgLvl = readLevel(player, "upgrade_Damage")
                        local multiLvl = readLevel(player, "upgrade_Multishot")

                        local interval = math.max(
                            settings.MinIntervalSeconds,
                            settings.FireIntervalSeconds - speedLvl * settings.SpeedPerLevel
                        )
                        nextShotAt[player] = now + interval

                        local damage = settings.BaseDamage + dmgLvl * settings.DamagePerLevel
                        local shotCount = 1 + math.min(4, multiLvl)
                        local baseDir = Vector3.new(target.X - origin.X, 0, target.Z - origin.Z)
                        if baseDir.Magnitude > 0.01 then
                            baseDir = baseDir.Unit
                            for _, angle in ipairs(Targeting.spreadAngles(shotCount, 0.28)) do
                                local rotated = (CFrame.Angles(0, angle, 0) * baseDir).Unit
                                table.insert(
                                    projectiles,
                                    spawnProjectile(
                                        api.folder,
                                        origin + Vector3.new(0, 0.5, 0) + rotated * 2.0,
                                        rotated,
                                        target.id,
                                        damage,
                                        player
                                    )
                                )
                            end
                        end
                    end
                end
            end
        end
    end)
end

function AutoAttack.Destroy(_ctx: any, api: any)
    api.running = false
    if api.connection then
        api.connection:Disconnect()
    end
    api.folder:Destroy()
end

return AutoAttack
