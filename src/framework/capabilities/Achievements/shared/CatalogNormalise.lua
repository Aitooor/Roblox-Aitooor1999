--!strict
-- Validation and normalisation for achievement catalog rules.

local CatalogTypes = require("./CatalogTypes")

export type Rule = CatalogTypes.Rule

local CatalogNormalise = {}

local function wholePositive(value: any, label: string): number
    if type(value) ~= "number" or value ~= value or value < 1 or value % 1 ~= 0 then
        error(`{label} must be a positive whole number`, 3)
    end
    return value
end

local function wholeNonNegative(value: any, fallback: number, label: string): number
    if value == nil then
        return fallback
    end
    if type(value) ~= "number" or value ~= value or value < 0 or value % 1 ~= 0 then
        error(`{label} must be a non-negative whole number`, 3)
    end
    return value
end

local function normaliseRule(raw: any): Rule
    if type(raw) ~= "table" then
        error("achievement rule must be a table", 3)
    end
    if type(raw.Id) ~= "string" or raw.Id == "" then
        error("achievement Id must be a non-empty string", 3)
    end
    if type(raw.Counter) ~= "string" or raw.Counter == "" or raw.Counter == "coins" then
        error(`achievement {raw.Id}: Counter must be a non-empty non-coins counter`, 3)
    end
    local title = if type(raw.Title) == "string" and raw.Title ~= "" then raw.Title else raw.Id
    local target = wholePositive(raw.Target, `achievement {raw.Id} Target`)
    local badgeId = wholeNonNegative(raw.BadgeId, 0, `achievement {raw.Id} BadgeId`)
    local rewardCoins = wholeNonNegative(raw.RewardCoins, 0, `achievement {raw.Id} RewardCoins`)

    return {
        Id = raw.Id,
        Title = title,
        Counter = raw.Counter,
        Target = target,
        BadgeId = badgeId,
        RewardCoins = rewardCoins,
    }
end

function CatalogNormalise.normalise(config: any?): { Rule }
    local rawList: any = nil
    if type(config) == "table" and type(config.Achievements) == "table" then
        rawList = config.Achievements.List
    end

    local source = if type(rawList) == "table" then rawList else CatalogTypes.DEFAULTS
    local rules: { Rule } = {}
    local seen: { [string]: boolean } = {}
    for _, entry in ipairs(source) do
        local rule = normaliseRule(entry)
        if seen[rule.Id] then
            error(`duplicate achievement Id "{rule.Id}"`, 2)
        end
        seen[rule.Id] = true
        table.insert(rules, rule)
    end
    return rules
end

return CatalogNormalise
