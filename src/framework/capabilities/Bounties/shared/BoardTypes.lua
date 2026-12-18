--!strict
-- Type definitions for Bounties.

export type Config = {
    BaseBounty: number,
    PerKillStep: number,
    MaxBounty: number,
    ClaimShare: number,
}

export type State = {
    bounties: { [string]: number },
    names: { [string]: string },
}

export type KillResult = {
    NewBounty: number,
    ClaimedCoins: number,
}

export type Row = {
    PlayerId: string,
    Name: string,
    Bounty: number,
}

export type Snapshot = {
    Top: { Row },
    Config: Config,
}

return {}
