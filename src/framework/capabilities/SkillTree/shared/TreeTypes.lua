--!strict
-- Shared SkillTree types.

export type Node = {
    Id: string,
    Title: string,
    Branch: string,
    MaxRank: number,
    BaseCost: number,
    CostScale: number,
    Requires: { [string]: number },
    Bonuses: { [string]: number },
}

export type Ranks = { [string]: number }
export type Tree = { Node }

export type Row = {
    Id: string,
    Title: string,
    Branch: string,
    Rank: number,
    MaxRank: number,
    NextCost: number?,
    Status: string,
}

return {}
