--!strict
-- Shared type definitions for Enemies wave planning.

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

return {}
