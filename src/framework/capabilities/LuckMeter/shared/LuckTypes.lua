--!strict
-- Type definitions for LuckMeter.

export type Config = {
    BaseLuck: number,
    MaxMultiplier: number,
    DefaultSurgeLabel: string,
}

export type SourceEntry = {
    key: string,
    bonus: number,
    expiresAt: number?,
}

export type SurgeState = {
    multiplier: number,
    expiresAt: number,
    label: string?,
}

export type LuckState = {
    sources: { [string]: SourceEntry },
    surge: SurgeState?,
}

export type SourceSnapshot = {
    Bonus: number,
    Remaining: number?,
}

export type Snapshot = {
    Total: number,
    Personal: number,
    SurgeActive: boolean,
    SurgeMultiplier: number,
    SurgeRemaining: number,
    SurgeLabel: string?,
    MaxMultiplier: number,
    Sources: { [string]: SourceSnapshot },
}

return {}
