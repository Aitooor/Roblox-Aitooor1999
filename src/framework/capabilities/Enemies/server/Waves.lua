--!strict
-- Wave lifecycle: counting, listing, spawning and resetting enemies.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Waves = require(ReplicatedStorage.Framework.Capability.Enemies.Waves)
local Types = require(script.Parent.Types)
local EnemyPart = require(script.Parent.EnemyPart)

local WaveControl = {}

function WaveControl.countAlive(state: Types.State): number
    local total = 0
    for _, enemy in pairs(state.active) do
        if enemy.alive then
            total += 1
        end
    end
    return total
end

function WaveControl.list(state: Types.State): { Types.ActiveEnemy }
    local list: { Types.ActiveEnemy } = {}
    for _, enemy in pairs(state.active) do
        if enemy.alive then
            table.insert(list, enemy)
        end
    end
    return list
end

local function destroyAll(items: { { part: BasePart } })
    for _, item in ipairs(items) do
        if item.part.Parent then
            item.part:Destroy()
        end
    end
    table.clear(items)
end

function WaveControl.reset(state: Types.State)
    for _, enemy in pairs(state.active) do
        enemy.alive = false
        if enemy.part.Parent then
            enemy.part:Destroy()
        end
    end
    table.clear(state.active)
    destroyAll(state.bolts)
    destroyAll(state.orbs)
    table.clear(state.hitCooldowns)
    state.wave = 0
    state.nextWaveAt = os.clock() + state.settings.WaveDelaySeconds
end

function WaveControl.spawn(state: Types.State, waveNumber: number)
    local settings = state.settings
    local plan = Waves.planWave(waveNumber, settings)
    state.wave = plan.wave
    for _, spawn in ipairs(plan.spawns) do
        state.nextId += 1
        local id = state.nextId
        local x = math.cos(spawn.angle) * settings.SpawnRadius
        local z = math.sin(spawn.angle) * settings.SpawnRadius
        local y = 1.4 + 1.8 * spawn.sizeScale
        local part, fill, baseColor = EnemyPart.create(state.folder, id, Vector3.new(x, y, z), spawn)
        state.active[id] = {
            id = id,
            archetype = spawn.archetype,
            part = part,
            fill = fill,
            hp = spawn.hp,
            maxHp = spawn.hp,
            speed = spawn.speed,
            reward = spawn.reward,
            sizeScale = spawn.sizeScale,
            ranged = spawn.ranged,
            fireCooldown = if spawn.ranged then 1.2 else 0,
            baseColor = baseColor,
            alive = true,
        }
    end
end

return WaveControl
