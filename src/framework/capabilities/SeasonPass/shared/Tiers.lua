--!strict
-- Pure SeasonPass tier definitions and helpers: no Roblox APIs, deterministic, unit-tested.

local Tiers = {}

export type Tier = {
    Id: string,
    Title: string,
    Xp: number,
    RewardCoins: number,
}

export type SnapshotRow = {
    Id: string,
    Title: string,
    Xp: number,
    CurrentXp: number,
    RewardCoins: number,
    Unlocked: boolean,
    Claimed: boolean,
    Claimable: boolean,
}

Tiers.DEFAULT_COUNTER = "Kills"

Tiers.DEFAULTS = {
    {
        Id = "tier_1",
        Title = "Bronze Pass",
        Xp = 5,
        RewardCoins = 25,
    },
    {
        Id = "tier_2",
        Title = "Silver Pass",
        Xp = 15,
        RewardCoins = 75,
    },
    {
        Id = "tier_3",
        Title = "Gold Pass",
        Xp = 30,
        RewardCoins = 150,
    },
    {
        Id = "tier_4",
        Title = "Diamond Pass",
        Xp = 50,
        RewardCoins = 300,
    },
} :: { Tier }

local function wholeNonNegative(value: any, label: string): number
    if type(value) ~= "number" or value ~= value or value < 0 or value % 1 ~= 0 then
        error(`{label} must be a non-negative whole number`, 3)
    end
    return value
end

local function normaliseTier(raw: any): Tier
    if type(raw) ~= "table" then
        error("season pass tier must be a table", 3)
    end
    if type(raw.Id) ~= "string" or raw.Id == "" then
        error("season pass tier Id must be a non-empty string", 3)
    end
    local title = if type(raw.Title) == "string" and raw.Title ~= "" then raw.Title else raw.Id
    local xp = wholeNonNegative(raw.Xp, `tier {raw.Id} Xp`)
    local rewardCoins = wholeNonNegative(raw.RewardCoins, `tier {raw.Id} RewardCoins`)

    return {
        Id = raw.Id,
        Title = title,
        Xp = xp,
        RewardCoins = rewardCoins,
    }
end

function Tiers.normalise(config: any?): { Tier }
    local rawList: any = nil
    if type(config) == "table" and type(config.SeasonPass) == "table" then
        rawList = config.SeasonPass.Tiers
    end

    local source: { any } = if type(rawList) == "table" then rawList else Tiers.DEFAULTS
    local seen: { [string]: boolean } = {}
    local out: { Tier } = {}

    for _, raw in ipairs(source) do
        local tier = normaliseTier(raw)
        if seen[tier.Id] then
            error(`duplicate season pass tier Id: {tier.Id}`, 2)
        end
        seen[tier.Id] = true
        table.insert(out, tier)
    end

    return out
end

function Tiers.counter(config: any?): string
    if type(config) == "table" and type(config.SeasonPass) == "table" then
        local configured = config.SeasonPass.Counter
        if type(configured) == "string" and configured ~= "" and configured ~= "coins" then
            return configured
        end
    end
    return Tiers.DEFAULT_COUNTER
end

function Tiers.find(tiers: { Tier }, id: string): Tier?
    for _, tier in ipairs(tiers) do
        if tier.Id == id then
            return tier
        end
    end
    return nil
end

function Tiers.rewardKey(tierOrId: Tier | string): string
    local id = if type(tierOrId) == "table" then tierOrId.Id else tierOrId
    return `season_pass_{id}`
end

function Tiers.isUnlocked(tier: Tier, xp: number): boolean
    if type(xp) ~= "number" or xp ~= xp then
        return false
    end
    return xp >= tier.Xp
end

function Tiers.canClaim(tier: Tier, xp: number, claimed: boolean): boolean
    if claimed then
        return false
    end
    return Tiers.isUnlocked(tier, xp)
end

function Tiers.snapshot(tiers: { Tier }, xp: number, claimedMap: { [string]: boolean }?): { SnapshotRow }
    local currentXp = if type(xp) == "number" and xp == xp and xp > 0 then xp else 0
    local claimedSet = claimedMap or {}
    local rows: { SnapshotRow } = {}

    for _, tier in ipairs(tiers) do
        local unlocked = Tiers.isUnlocked(tier, currentXp)
        local claimed = claimedSet[tier.Id] == true
        local claimable = Tiers.canClaim(tier, currentXp, claimed)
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

return Tiers
