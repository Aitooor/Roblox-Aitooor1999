--!strict
-- Shared types for AutoSell filter configuration, item candidates, and snapshots.

export type FilterConfig = {
    Enabled: boolean,
    KeepLocked: boolean,
    Rarities: { [string]: boolean },
}

export type ItemCandidate = {
    Rarity: string,
    Locked: boolean?,
}

export type Decision = {
    Sell: boolean,
    Reason: string,
}

return {}
