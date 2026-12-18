--!strict
-- Shared types for Mastery tracks, milestones, progress, and UI snapshots.

export type MilestoneDef = {
    Level: number,
    Id: string,
    Label: string,
}

export type TrackDef = {
    Id: string,
    Label: string,
    BaseXp: number,
    Growth: number,
    MaxLevel: number,
    Milestones: { MilestoneDef },
}

export type TrackProgress = {
    TrackId: string,
    Level: number,
    Xp: number,
    NextXp: number,
}

export type GainResult = {
    TrackId: string,
    Level: number,
    Xp: number,
    NextXp: number,
    LeveledUp: boolean,
    LevelsGained: number,
    Unlocked: { MilestoneDef },
}

export type SnapshotRow = {
    Id: string,
    Label: string,
    Level: number,
    MaxLevel: number,
    Xp: number,
    NextXp: number,
    UnlockedCount: number,
    TotalMilestones: number,
}

return {}
