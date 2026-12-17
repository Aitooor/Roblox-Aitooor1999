--!strict
-- Shared type definitions for the Enemies server modules.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Waves = require(ReplicatedStorage.Framework.Capability.Enemies.Waves)

export type ActiveEnemy = {
    id: number,
    archetype: Waves.Archetype,
    part: BasePart,
    fill: Frame,
    hp: number,
    maxHp: number,
    speed: number,
    reward: number,
    sizeScale: number,
    ranged: boolean,
    fireCooldown: number,
    baseColor: Color3,
    alive: boolean,
}

export type ActiveBolt = {
    part: BasePart,
    velocity: Vector3,
    expiresAt: number,
}

export type ActiveOrb = {
    part: BasePart,
    reward: number,
    spawnedAt: number,
}

export type Entry = { player: Player, root: BasePart, hum: Humanoid }

export type State = {
    settings: any,
    folder: Folder,
    nextId: number,
    wave: number,
    nextWaveAt: number,
    active: { [number]: ActiveEnemy },
    bolts: { ActiveBolt },
    orbs: { ActiveOrb },
    hitCooldowns: { [Player]: number },
    killed: any,
    lootCollected: any,
    waveCleared: any,
}

return {}
