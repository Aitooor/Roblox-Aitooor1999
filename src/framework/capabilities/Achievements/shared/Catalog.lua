--!strict
-- Pure achievement catalog: no Roblox APIs, deterministic, unit-tested.

local Catalog = {}

export type Rule = {
    Id: string,
    Title: string,
    Counter: string,
    Target: number,
    BadgeId: number?,
    RewardCoins: number?,
}

export type SnapshotRow = {
    Id: string,
    Title: string,
    Counter: string,
    Progress: number,
    Target: number,
    Unlocked: boolean,
    BadgeId: number?,
    RewardCoins: number?,
}

Catalog.DEFAULTS = {
    {
        Id = "first_orb",
        Title = "First Orb",
        Counter = "orbs",
        Target = 1,
        BadgeId = 0,
        RewardCoins = 25,
    },
    {
        Id = "orb_collector",
        Title = "Orb Collector",
        Counter = "orbs",
        Target = 25,
        BadgeId = 0,
        RewardCoins = 100,
    },
    {
        Id = "enemy_slayer",
        Title = "Enemy Slayer",
        Counter = "enemies_killed",
        Target = 10,
        BadgeId = 0,
        RewardCoins = 150,
    },
} :: { Rule }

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

function Catalog.normalise(config: any?): { Rule }
    local rawList: any = nil
    if type(config) == "table" and type(config.Achievements) == "table" then
        rawList = config.Achievements.List
    end

    local source = if type(rawList) == "table" then rawList else Catalog.DEFAULTS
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

function Catalog.find(rules: { Rule }, id: string): Rule?
    for _, rule in ipairs(rules) do
        if rule.Id == id then
            return rule
        end
    end
    return nil
end

function Catalog.rewardKey(rule: Rule): string
    return `achievement_{rule.Id}`
end

function Catalog.progress(rule: Rule, count: number): number
    if type(count) ~= "number" or count ~= count or count < 0 then
        return 0
    end
    return math.min(math.floor(count), rule.Target)
end

function Catalog.isUnlocked(rule: Rule, count: number): boolean
    return Catalog.progress(rule, count) >= rule.Target
end

function Catalog.snapshot(
    rules: { Rule },
    counts: { [string]: number }?,
    unlockedMap: { [string]: boolean }?
): { SnapshotRow }
    local rows: { SnapshotRow } = {}
    for _, rule in ipairs(rules) do
        local count = if type(counts) == "table" and type(counts[rule.Counter]) == "number"
            then counts[rule.Counter]
            else 0
        local progress = Catalog.progress(rule, count)
        local unlocked = (type(unlockedMap) == "table" and unlockedMap[rule.Id] == true)
            or Catalog.isUnlocked(rule, count)
        table.insert(rows, {
            Id = rule.Id,
            Title = rule.Title,
            Counter = rule.Counter,
            Progress = progress,
            Target = rule.Target,
            Unlocked = unlocked,
            BadgeId = rule.BadgeId,
            RewardCoins = rule.RewardCoins,
        })
    end
    return rows
end

return Catalog
