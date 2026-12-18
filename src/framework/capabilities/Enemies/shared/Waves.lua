--!strict
-- Pure wave planning rules for Enemies: no Roblox APIs, deterministic, unit-tested.

local WaveArchetypes = require("./WaveArchetypes")
local WaveSettings = require("./WaveSettings")
local WaveTypes = require("./WaveTypes")

local Waves = {}

export type Settings = WaveTypes.Settings
export type Archetype = WaveTypes.Archetype
export type EnemySpawn = WaveTypes.EnemySpawn
export type WavePlan = WaveTypes.WavePlan

Waves.resolve = WaveSettings.resolve

function Waves.planWave(waveNumber: number, settings: Settings): WavePlan
    if type(waveNumber) ~= "number" or waveNumber < 1 or waveNumber ~= math.floor(waveNumber) then
        error("waveNumber must be a positive integer", 2)
    end
    local step = waveNumber - 1
    local count = settings.BaseCount + step * settings.CountPerWave
    local hp = math.max(1, math.round(settings.BaseHp * (settings.HpGrowth ^ step)))
    local speed = settings.BaseSpeed + step * settings.SpeedPerWave
    local reward = math.max(0, math.round(settings.RewardCoins * (1 + step * 0.15)))

    local spawnAngles: { number } = {}
    local spawns: { EnemySpawn } = {}
    for index = 1, count do
        local angle = ((index - 1) / count) * math.pi * 2
        table.insert(spawnAngles, angle)
        local archetype = WaveArchetypes.archetypeFor(waveNumber, index)
        table.insert(spawns, WaveArchetypes.buildSpawn(archetype, angle, hp, speed, reward))
    end

    return {
        wave = waveNumber,
        count = count,
        hp = hp,
        speed = speed,
        reward = reward,
        spawnAngles = spawnAngles,
        spawns = spawns,
    }
end

return Waves
