--!strict
-- Player profile type definitions for GrowBrainrotEgg.

export type CreatureEntry = {
    creatureId: string,
    mutationId: string,
    baseCps: number,
}

export type Profile = {
    ledger: any,
    megaUntil: number,
    coins: number,
    essences: { [string]: number },
    ownedTools: { [string]: boolean },
    equippedTool: string,
    eggs: { [string]: number },
    creatures: { CreatureEntry },
    collection: { [string]: boolean },
    claimedMilestones: { [string]: boolean },
    rebirths: number,
    totalEarned: number,
    lastSeen: number,
    lastHit: number,
    ownedAvatars: { [number]: boolean },
    equippedAvatar: number,
    ownedPasses: { [string]: boolean },
    claimedPlaytime: { [number]: boolean },
    lastSpin: number,
    freeSpins: number,
    seasonClaims: { [string]: boolean },
    autoSell: boolean,
    autoSmash: boolean,
    dailyIndex: number,
    dailyDay: number,
    codes: { [string]: boolean },
    vipDay: number,
    passXp: number,
    passPremium: boolean,
    joinTime: number,
    luckBoostUntil: number,
    coinBoostUntil: number,
    questDay: number,
    questProgress: { [string]: number },
    claimedQuests: { [string]: boolean },
    claimedMastery: { [string]: boolean },
    chestClaims: { [string]: number },
    toolEnchant: string,
    giantEggEnergy: number?,
    giantEggLevel: number?,
    giantEggMutation: string?,
}

return {}
