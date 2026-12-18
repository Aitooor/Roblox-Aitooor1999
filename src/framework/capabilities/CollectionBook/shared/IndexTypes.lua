--!strict
-- IndexTypes: shared type definitions for the collection book.

export type Entry = { Id: string, Title: string, Category: string, Rarity: string }
export type Milestone = { Id: string, Label: string, RequiredCount: number, RewardCoins: number }
export type Config = { Entries: { Entry }, Milestones: { Milestone } }
export type Completion = { Discovered: number, Total: number, Percent: number }
export type Row = {
    Id: string,
    Label: string,
    RequiredCount: number,
    RewardCoins: number,
    Claimed: boolean,
    Claimable: boolean,
}
export type Snapshot = {
    Completion: Completion,
    Entries: { { Id: string, Title: string, Category: string, Rarity: string, Discovered: boolean } },
    Milestones: { Row },
}

return {}
