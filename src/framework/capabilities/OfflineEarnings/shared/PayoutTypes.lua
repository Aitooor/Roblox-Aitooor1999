--!strict
-- OfflineEarnings: shared types.

export type Config = {
    RatePerMinute: number,
    MinOfflineSeconds: number,
    MaxOfflineSeconds: number,
    VipMultiplier: number,
}

export type Result = {
    Eligible: boolean,
    ElapsedSeconds: number,
    Coins: number,
    BaseCoins: number,
    Multiplier: number,
}

return {}
