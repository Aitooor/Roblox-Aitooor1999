--!strict
-- Pure wave planning rules for Enemies: no Roblox APIs, deterministic, unit-tested.

local Waves = {}

export type Settings = {
    BaseCount: number,
    CountPerWave: number,
    BaseHp: number,
    HpGrowth: number,
    BaseSpeed: number,
    SpeedPerWave: number,
    RewardCoins: number,
    ContactDamage: number,
    WaveDelaySeconds: number,
    SpawnRadius: number,
}

export type Archetype = "Chaser" | "Ranged" | "Brute" | "Boss"

export type EnemySpawn = {
    archetype: Archetype,
    angle: number,
    hp: number,
    speed: number,
    reward: number,
    sizeScale: number,
    ranged: boolean,
}

export type WavePlan = {
    wave: number,
    count: number,
    hp: number,
    speed: number,
    reward: number,
    spawnAngles: { number },
    spawns: { EnemySpawn },
}

local DEFAULTS: Settings = {
    BaseCount = 4,
    CountPerWave = 2,
    BaseHp = 30,
    HpGrowth = 1.25,
    BaseSpeed = 9,
    SpeedPerWave = 0.4,
    RewardCoins = 10,
    ContactDamage = 15,
    WaveDelaySeconds = 2,
    SpawnRadius = 26,
}

local function positiveNumber(value: any, fallback: number): number
    if type(value) == "number" and value > 0 then
        return value
    end
    return fallback
end

local function nonNegativeNumber(value: any, fallback: number): number
    if type(value) == "number" and value >= 0 then
        return value
    end
    return fallback
end

function Waves.resolve(config: any): Settings
    local raw = if type(config) == "table" then config.Enemies else nil
    if type(raw) ~= "table" then
        return table.clone(DEFAULTS)
    end
    return {
        BaseCount = math.max(1, math.floor(positiveNumber(raw.BaseCount, DEFAULTS.BaseCount))),
        CountPerWave = math.floor(nonNegativeNumber(raw.CountPerWave, DEFAULTS.CountPerWave)),
        BaseHp = positiveNumber(raw.BaseHp, DEFAULTS.BaseHp),
        HpGrowth = positiveNumber(raw.HpGrowth, DEFAULTS.HpGrowth),
        BaseSpeed = positiveNumber(raw.BaseSpeed, DEFAULTS.BaseSpeed),
        SpeedPerWave = nonNegativeNumber(raw.SpeedPerWave, DEFAULTS.SpeedPerWave),
        RewardCoins = math.floor(nonNegativeNumber(raw.RewardCoins, DEFAULTS.RewardCoins)),
        ContactDamage = positiveNumber(raw.ContactDamage, DEFAULTS.ContactDamage),
        WaveDelaySeconds = nonNegativeNumber(raw.WaveDelaySeconds, DEFAULTS.WaveDelaySeconds),
        SpawnRadius = positiveNumber(raw.SpawnRadius, DEFAULTS.SpawnRadius),
    }
end

local function archetypeFor(waveNumber: number, index: number): Archetype
    if waveNumber % 5 == 0 and index == 1 then
        return "Boss"
    end
    if waveNumber >= 3 and index % 4 == 0 then
        return "Brute"
    end
    if waveNumber >= 2 and index % 3 == 0 then
        return "Ranged"
    end
    return "Chaser"
end

local function buildSpawn(
    archetype: Archetype,
    angle: number,
    baseHp: number,
    baseSpeed: number,
    baseReward: number
): EnemySpawn
    if archetype == "Boss" then
        return {
            archetype = "Boss",
            angle = angle,
            hp = math.max(1, math.round(baseHp * 5)),
            speed = math.max(4, baseSpeed * 0.8),
            reward = baseReward * 5,
            sizeScale = 1.9,
            ranged = false,
        }
    end
    if archetype == "Brute" then
        return {
            archetype = "Brute",
            angle = angle,
            hp = math.max(1, math.round(baseHp * 2.2)),
            speed = math.max(4, baseSpeed * 0.75),
            reward = math.round(baseReward * 2),
            sizeScale = 1.4,
            ranged = false,
        }
    end
    if archetype == "Ranged" then
        return {
            archetype = "Ranged",
            angle = angle,
            hp = math.max(1, math.round(baseHp * 0.8)),
            speed = baseSpeed * 0.9,
            reward = math.round(baseReward * 1.25),
            sizeScale = 0.95,
            ranged = true,
        }
    end
    return {
        archetype = "Chaser",
        angle = angle,
        hp = baseHp,
        speed = baseSpeed,
        reward = baseReward,
        sizeScale = 1,
        ranged = false,
    }
end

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
        local archetype = archetypeFor(waveNumber, index)
        table.insert(spawns, buildSpawn(archetype, angle, hp, speed, reward))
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
