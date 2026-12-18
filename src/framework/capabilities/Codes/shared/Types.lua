--!strict
-- Shared data contracts for the promo code registry.

export type CodeEntry = {
    Code: string,
    Coins: number,
    Label: string,
}

export type Row = {
    Code: string,
    Label: string,
    Coins: number,
    Redeemed: boolean,
    Redeemable: boolean,
}

return {}
