--!strict
-- Ranged enemy bolts: creation and per-frame stepping.

local Types = require(script.Parent.Types)

local BOLT_SPEED = 28
local BOLT_LIFETIME = 2.5
local BOLT_HIT_RADIUS = 2.4

local Bolts = {}

function Bolts.create(folder: Folder, origin: Vector3, target: Vector3): Types.ActiveBolt
    local flat = Vector3.new(target.X - origin.X, 0, target.Z - origin.Z)
    local dir = if flat.Magnitude > 0.01 then flat.Unit else Vector3.new(0, 0, 1)

    local bolt = Instance.new("Part")
    bolt.Name = "EnemyBolt"
    bolt.Shape = Enum.PartType.Ball
    bolt.Size = Vector3.new(1.1, 1.1, 1.1)
    bolt.Position = Vector3.new(origin.X, 2.8, origin.Z) + dir * 1.6
    bolt.Anchored = true
    bolt.CanCollide = false
    bolt.Material = Enum.Material.Neon
    bolt.Color = Color3.fromRGB(255, 58, 58)
    bolt.Parent = folder

    return {
        part = bolt,
        velocity = dir * BOLT_SPEED,
        expiresAt = os.clock() + BOLT_LIFETIME,
    }
end

function Bolts.step(state: Types.State, living: { Types.Entry }, dt: number, now: number)
    local bolts = state.bolts
    for index = #bolts, 1, -1 do
        local bolt = bolts[index]
        local nextPos = bolt.part.Position + bolt.velocity * dt
        bolt.part.Position = nextPos

        local hit = false
        for _, entry in ipairs(living) do
            if (entry.root.Position - nextPos).Magnitude <= BOLT_HIT_RADIUS then
                entry.hum:TakeDamage(state.settings.ContactDamage)
                hit = true
                break
            end
        end

        if hit or now >= bolt.expiresAt then
            bolt.part:Destroy()
            table.remove(bolts, index)
        end
    end
end

return Bolts
