--!strict
-- Per-frame enemy behavior: chase, ranged kiting/firing, contact damage.

local Types = require(script.Parent.Types)
local Bolts = require(script.Parent.Bolts)
local Movement = require(script.Parent.Movement)
local PlayerQuery = require(script.Parent.Players)

local RANGED_STOP_MIN = 11
local RANGED_STOP_MAX = 22
local RANGED_COOLDOWN = 2.2

local EnemyAI = {}

local function moveTo(enemy: Types.ActiveEnemy, pos: Vector3, yPos: number, look: Vector3)
    Movement.update(enemy, Vector3.new(pos.X, yPos, pos.Z), look)
end

local function stepRanged(state: Types.State, enemy: Types.ActiveEnemy, dt: number, flat: Vector3, targetPos: Vector3)
    local current = enemy.part.Position
    local dist = flat.Magnitude
    local yPos = 1.4 + 1.8 * enemy.sizeScale

    if dist > RANGED_STOP_MAX then
        local step = math.min(dist, enemy.speed * dt)
        moveTo(enemy, current + flat.Unit * step, yPos, targetPos)
    elseif dist < RANGED_STOP_MIN and dist > 0.1 then
        local step = math.min(RANGED_STOP_MIN - dist, enemy.speed * 0.7 * dt)
        moveTo(enemy, current - flat.Unit * step, yPos, targetPos)
    else
        moveTo(enemy, current, yPos, targetPos)
    end

    enemy.fireCooldown -= dt
    if enemy.fireCooldown <= 0 and dist <= RANGED_STOP_MAX + 4 then
        enemy.fireCooldown = RANGED_COOLDOWN
        table.insert(state.bolts, Bolts.create(state.folder, current, targetPos))
    end
end

local function stepMelee(
    state: Types.State,
    enemy: Types.ActiveEnemy,
    entry: Types.Entry,
    dt: number,
    flat: Vector3,
    now: number
)
    local dist = flat.Magnitude
    local contactRange = 2.0 + 0.6 * enemy.sizeScale
    if dist > contactRange then
        local yPos = 1.4 + 1.8 * enemy.sizeScale
        local step = math.min(dist, enemy.speed * dt)
        moveTo(enemy, enemy.part.Position + flat.Unit * step, yPos, entry.root.Position)
    elseif (state.hitCooldowns[entry.player] or 0) <= now then
        state.hitCooldowns[entry.player] = now + 1.0
        entry.hum:TakeDamage(state.settings.ContactDamage)
    end
end

function EnemyAI.step(state: Types.State, living: { Types.Entry }, dt: number, now: number)
    for _, enemy in pairs(state.active) do
        if enemy.alive then
            local entry = PlayerQuery.nearest(living, enemy.part.Position)
            if entry then
                local current = enemy.part.Position
                local targetPos = entry.root.Position
                local flat = Vector3.new(targetPos.X - current.X, 0, targetPos.Z - current.Z)
                if enemy.ranged then
                    stepRanged(state, enemy, dt, flat, targetPos)
                else
                    stepMelee(state, enemy, entry, dt, flat, now)
                end
            end
        end
    end
end

return EnemyAI
