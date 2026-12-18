--!strict
-- Combat HitHelper (server): character part lookup, knockback application, and Hit event dispatch.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Hitbox = require(ReplicatedStorage.Framework.Capability.Combat.Hitbox)

local HitHelper = {}

function HitHelper.getCharacterParts(player: Player): (BasePart?, Humanoid?)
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

function HitHelper.applyKnockback(part: BasePart, origin: Vector3, pos: Vector3, config: any)
    local kb = Hitbox.knockbackVector(origin, pos, config.Knockback, config.KnockbackLift)
    part.AssemblyLinearVelocity = Vector3.new(kb.X, kb.Y, kb.Z)
end

function HitHelper.fireHit(
    hitEvent: RemoteEvent,
    attacker: Player,
    targetType: string,
    targetId: any,
    pos: Vector3,
    damage: number
)
    hitEvent:FireAllClients({
        attacker = attacker.UserId,
        targetType = targetType,
        targetId = targetId,
        position = pos,
        damage = damage,
    })
end

return HitHelper
