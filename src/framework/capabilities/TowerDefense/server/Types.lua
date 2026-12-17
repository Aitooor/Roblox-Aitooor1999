--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Path = require(ReplicatedStorage.Framework.Capability.TowerDefense.Path)

export type ActiveTower = {
    padIndex: number,
    tower: Path.TowerDef,
    owner: Player?,
    part: Part,
    cooldown: number,
}

export type ActiveEnemy = {
    part: Part,
    wpIndex: number,
    hp: number,
    maxHp: number,
    speed: number,
    reward: number,
    alive: boolean,
}

export type State = {
    economy: any,
    progress: any,
    stateEvent: RemoteEvent,
    arena: Folder,
    padParts: { Part },
    occupied: { [number]: ActiveTower },
    enemies: { ActiveEnemy },
    wave: number,
    nextWaveAt: number,
    spawningWave: boolean,
    running: boolean,
    connections: { RBXScriptConnection },
}

return {}
