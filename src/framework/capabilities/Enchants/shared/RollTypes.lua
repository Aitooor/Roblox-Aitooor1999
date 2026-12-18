--!strict
-- Shared types for Enchants configuration, rolled slots, and snapshots.

export type StatMap = { [string]: number }

export type EnchantDef = {
    Id: string,
    Title: string,
    Weight: number,
    Stats: StatMap,
}

export type EnchantConfig = {
    MaxSlots: number,
    BaseCost: number,
    LockCostMult: number,
    TierWeights: { number },
    Enchants: { EnchantDef },
    ById: { [string]: EnchantDef },
}

export type SlotEntry = {
    Id: string,
    Title: string,
    Tier: number,
    Roman: string,
    Stats: StatMap,
}

export type SlotView = {
    Slot: number,
    Locked: boolean,
    Enchant: SlotEntry?,
}

export type EnchantSnapshot = {
    MaxSlots: number,
    RerollCost: number,
    LockedCount: number,
    Coins: number,
    CanReroll: boolean,
    Slots: { SlotView },
    Bonuses: StatMap,
}

return {}
