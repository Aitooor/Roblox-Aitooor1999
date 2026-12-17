--!strict
-- Magnetic loot orbs: creation and per-frame stepping.

local Types = require(script.Parent.Types)
local PlayerQuery = require(script.Parent.Players)

local ORB_MAGNET_RADIUS = 28
local ORB_PICKUP_RADIUS = 2.6
local ORB_SPEED = 36

local Orbs = {}

function Orbs.create(folder: Folder, pos: Vector3, reward: number): Types.ActiveOrb
    local orb = Instance.new("Part")
    orb.Name = "LootOrb"
    orb.Shape = Enum.PartType.Ball
    orb.Size = Vector3.new(1.3, 1.3, 1.3)
    orb.Position = Vector3.new(pos.X, 1.8, pos.Z)
    orb.Anchored = true
    orb.CanCollide = false
    orb.Material = Enum.Material.Neon
    orb.Color = Color3.fromRGB(255, 212, 56)
    orb.Parent = folder

    local light = Instance.new("PointLight")
    light.Color = Color3.fromRGB(255, 212, 56)
    light.Range = 8
    light.Brightness = 1.5
    light.Parent = orb

    return { part = orb, reward = reward, spawnedAt = os.clock() }
end

function Orbs.step(state: Types.State, living: { Types.Entry }, dt: number, now: number)
    local orbs = state.orbs
    for index = #orbs, 1, -1 do
        local orb = orbs[index]
        local orbPos = orb.part.Position
        local entry, bestDist = PlayerQuery.nearest(living, orbPos)

        if entry and bestDist <= ORB_PICKUP_RADIUS then
            local reward = orb.reward
            orb.part:Destroy()
            table.remove(orbs, index)
            state.lootCollected:fire(entry.player, reward)
        elseif entry and bestDist <= ORB_MAGNET_RADIUS then
            local delta = entry.root.Position - orbPos
            local step = math.min(bestDist, ORB_SPEED * dt)
            orb.part.Position = orbPos + delta.Unit * step
        else
            local bob = math.sin((now - orb.spawnedAt) * 4) * 0.25
            orb.part.Position = Vector3.new(orbPos.X, 1.8 + bob, orbPos.Z)
        end
    end
end

return Orbs
