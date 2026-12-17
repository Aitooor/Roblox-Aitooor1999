--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Path = require(ReplicatedStorage.Framework.Capability.TowerDefense.Path)
local Types = require(script.Parent.Types)
local Vec = require(script.Parent.Vec)

local Enemies = {}

local WAVE_INTERVAL = 6
local ENEMY_SPAWN_INTERVAL = 1.1
local BASE_ENEMY_HP = 40
local BASE_ENEMY_SPEED = 10
local BASE_ENEMY_REWARD = 10

local function spawnEnemy(state: Types.State, waveNum: number)
    local part = Instance.new("Part")
    part.Name = `Enemy_W{waveNum}`
    part.Anchored = true
    part.CanCollide = false
    part.Material = Enum.Material.SmoothPlastic
    part.Color = Color3.fromRGB(220, 60, 80)
    part.Size = Vector3.new(2.4, 2.4, 2.4)
    part.Position = Vec.toVector3(Path.Waypoints[1])
    part.Parent = state.arena

    local maxHp = BASE_ENEMY_HP + (waveNum - 1) * 15
    table.insert(state.enemies, {
        part = part,
        wpIndex = 2,
        hp = maxHp,
        maxHp = maxHp,
        speed = BASE_ENEMY_SPEED + math.min(waveNum, 10) * 0.5,
        reward = BASE_ENEMY_REWARD + math.floor(waveNum / 2) * 2,
        alive = true,
    })
end

function Enemies.spawnWave(state: Types.State, waveNum: number)
    state.spawningWave = true
    local count = 3 + waveNum * 2
    task.spawn(function()
        for _ = 1, count do
            if not state.running then
                break
            end
            spawnEnemy(state, waveNum)
            task.wait(ENEMY_SPAWN_INTERVAL)
        end
        state.spawningWave = false
        state.nextWaveAt = WAVE_INTERVAL
    end)
end

function Enemies.advance(state: Types.State, dt: number)
    local enemies = state.enemies
    for i = #enemies, 1, -1 do
        local enemy = enemies[i]
        if not enemy.alive or enemy.part.Parent == nil then
            table.remove(enemies, i)
        else
            local targetWp = Path.Waypoints[enemy.wpIndex]
            if not targetWp then
                enemy.alive = false
                enemy.part:Destroy()
                table.remove(enemies, i)
            else
                local targetPos = Vec.toVector3(targetWp)
                local currentPos = enemy.part.Position
                local delta = targetPos - currentPos
                local dist = delta.Magnitude
                local step = enemy.speed * dt
                if dist <= step then
                    enemy.part.Position = targetPos
                    enemy.wpIndex += 1
                elseif dist > 0 then
                    enemy.part.Position = currentPos + delta.Unit * step
                end
            end
        end
    end
end

return Enemies
