--!strict
-- Type definitions for DungeonRuns.

export type Stage = {
    Id: string,
    Name: string,
    HpMult: number,
    RewardMult: number,
    EntryCost: number,
    Requires: string?,
}

export type Config = {
    Stages: { Stage },
    BaseHp: number,
    BaseReward: number,
}

export type ScaledStats = {
    Hp: number,
    Reward: number,
}

export type ClearResult = {
    StageId: string,
    BestTime: number,
    IsNewBest: boolean,
}

export type StageRow = {
    Id: string,
    Name: string,
    HpMult: number,
    RewardMult: number,
    EntryCost: number,
    Requires: string?,
    Unlocked: boolean,
    Cleared: boolean,
    BestTime: number?,
    CanEnter: boolean,
    Reason: string?,
}

export type Snapshot = {
    Stages: { StageRow },
    ActiveStageId: string?,
    Coins: number,
}

return {}
