--!strict
-- Pure SeasonPass tier config normalisation and counter resolution.

local TierDefaults = require("./TierDefaults")

export type Tier = TierDefaults.Tier

local TierNormalise = {}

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

function TierNormalise.normalise(config: any?): { Tier }
    local rawList: any = nil
    if type(config) == "table" and type(config.SeasonPass) == "table" then
        rawList = config.SeasonPass.Tiers
    end

    local source: { any } = if type(rawList) == "table" then rawList else TierDefaults.DEFAULTS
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

function TierNormalise.counter(config: any?): string
    if type(config) == "table" and type(config.SeasonPass) == "table" then
        local configured = config.SeasonPass.Counter
        if type(configured) == "string" and configured ~= "" and configured ~= "coins" then
            return configured
        end
    end
    return TierDefaults.DEFAULT_COUNTER
end

return TierNormalise
