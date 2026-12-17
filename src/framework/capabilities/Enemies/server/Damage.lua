--!strict
-- Applies damage to an enemy, handling death, loot and wave clearing.

local Types = require(script.Parent.Types)
local Effects = require(script.Parent.Effects)
local Orbs = require(script.Parent.Orbs)
local WaveControl = require(script.Parent.Waves)

local Damage = {}

local function kill(state: Types.State, enemy: Types.ActiveEnemy, attacker: Player?)
    enemy.alive = false
    local reward = enemy.reward
    local deathPos = enemy.part.Position
    enemy.part:Destroy()
    state.active[enemy.id] = nil
    Effects.deathBurst(state.folder, deathPos, enemy.sizeScale)
    if reward > 0 then
        table.insert(state.orbs, Orbs.create(state.folder, deathPos, reward))
    end
    state.killed:fire(attacker, reward, state.wave)
    if WaveControl.countAlive(state) == 0 then
        state.nextWaveAt = os.clock() + state.settings.WaveDelaySeconds
        state.waveCleared:fire(attacker, state.wave)
    end
end

function Damage.apply(state: Types.State, id: number, amount: number, attacker: Player?): boolean
    local enemy = state.active[id]
    if not enemy or not enemy.alive or amount <= 0 then
        return false
    end
    enemy.hp = math.max(0, enemy.hp - amount)
    enemy.fill.Size = UDim2.fromScale(math.clamp(enemy.hp / enemy.maxHp, 0, 1), 1)
    Effects.damagePopup(state.folder, enemy.part.Position, amount)
    enemy.part.Color = Color3.fromRGB(255, 255, 255)
    task.delay(0.08, function()
        if enemy.alive and enemy.part.Parent then
            enemy.part.Color = enemy.baseColor
        end
    end)
    if enemy.hp <= 0 then
        kill(state, enemy, attacker)
    end
    return true
end

return Damage
