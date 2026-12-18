--!strict
-- Pure SeasonPass tier queries, unlock/claim checks, and snapshot builder.

local TierDefaults = require("./TierDefaults")

export type Tier = TierDefaults.Tier
export type SnapshotRow = TierDefaults.SnapshotRow

local TierProgress = {}

function TierProgress.find(tiers: { Tier }, id: string): Tier?
    for _, tier in ipairs(tiers) do
        if tier.Id == id then
            return tier
        end
    end
    return nil
end

function TierProgress.rewardKey(tierOrId: Tier | string): string
    local id = if type(tierOrId) == "table" then tierOrId.Id else tierOrId
    return `season_pass_{id}`
end

function TierProgress.isUnlocked(tier: Tier, xp: number): boolean
    if type(xp) ~= "number" or xp ~= xp then
        return false
    end
    return xp >= tier.Xp
end

function TierProgress.canClaim(tier: Tier, xp: number, claimed: boolean): boolean
    if claimed then
        return false
    end
    return TierProgress.isUnlocked(tier, xp)
end

function TierProgress.snapshot(tiers: { Tier }, xp: number, claimedMap: { [string]: boolean }?): { SnapshotRow }
    local currentXp = if type(xp) == "number" and xp == xp and xp > 0 then xp else 0
    local claimedSet: { [string]: boolean } = claimedMap or {}
    local rows: { SnapshotRow } = {}

    for _, tier in ipairs(tiers) do
        local unlocked = TierProgress.isUnlocked(tier, currentXp)
        local claimed = claimedSet[tier.Id] == true
        local claimable = TierProgress.canClaim(tier, currentXp, claimed)
        table.insert(rows, {
            Id = tier.Id,
            Title = tier.Title,
            Xp = tier.Xp,
            CurrentXp = math.min(currentXp, tier.Xp),
            RewardCoins = tier.RewardCoins,
            Unlocked = unlocked,
            Claimed = claimed,
            Claimable = claimable,
        })
    end

    return rows
end

return TierProgress
