--!strict
-- Shared data types for quest board definitions and client snapshot rows.

export type Quest = {
    Id: string,
    Title: string,
    Counter: string,
    Target: number,
    RewardCoins: number,
}

export type Row = {
    Id: string,
    Title: string,
    Counter: string,
    Progress: number,
    Target: number,
    RewardCoins: number,
    Claimed: boolean,
    Claimable: boolean,
}

return {}
