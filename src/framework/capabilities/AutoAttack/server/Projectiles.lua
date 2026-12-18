--!strict
-- Projectiles: spawns, advances, and resolves hits for AutoAttack arrow bolts.

local Projectiles = {}

export type Projectile = {
    part: BasePart,
    targetId: number,
    direction: Vector3,
    damage: number,
    owner: Player,
    remaining: number,
}

function Projectiles.spawn(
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

function Projectiles.stepAll(projectiles: { Projectile }, dt: number, speed: number, enemies: any)
    for index = #projectiles, 1, -1 do
        local proj = projectiles[index]
        proj.remaining -= dt
        local nextPos = proj.part.Position + proj.direction * speed * dt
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
end

return Projectiles
