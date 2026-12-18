--!strict
-- EffectTypes: shared type definitions for StatusEffects.

export type EffectSpec = {
    Id: string,
    Title: string,
    Icon: string,
    Kind: string,
    Duration: number,
    MaxStacks: number,
    Stats: { [string]: number },
    DotDamage: number,
    DotInterval: number,
    Color: { number }?,
}

export type Config = {
    Effects: { [string]: EffectSpec },
}

export type ActiveEffect = {
    Id: string,
    Stacks: number,
    AppliedAt: number,
    ExpiresAt: number,
    Duration: number,
    NextTickAt: number,
}

export type State = { [string]: ActiveEffect }

export type DotTick = {
    Id: string,
    Damage: number,
    Stacks: number,
}

export type SnapshotEntry = {
    Id: string,
    Title: string,
    Icon: string,
    Kind: string,
    Stacks: number,
    Duration: number,
    Remaining: number,
    ExpiresAt: number,
    Color: { number }?,
}

return {}
