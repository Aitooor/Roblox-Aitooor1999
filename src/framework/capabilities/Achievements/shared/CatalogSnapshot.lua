--!strict
-- Achievement lookup, progress calculation, and snapshot building.

local CatalogTypes = require("./CatalogTypes")

export type Rule = CatalogTypes.Rule
export type SnapshotRow = CatalogTypes.SnapshotRow

local CatalogSnapshot = {}

function CatalogSnapshot.find(rules: { Rule }, id: string): Rule?
    for _, rule in ipairs(rules) do
        if rule.Id == id then
            return rule
        end
    end
    return nil
end

function CatalogSnapshot.rewardKey(rule: Rule): string
    return `achievement_{rule.Id}`
end

function CatalogSnapshot.progress(rule: Rule, count: number): number
    if type(count) ~= "number" or count ~= count or count < 0 then
        return 0
    end
    return math.min(math.floor(count), rule.Target)
end

function CatalogSnapshot.isUnlocked(rule: Rule, count: number): boolean
    return CatalogSnapshot.progress(rule, count) >= rule.Target
end

function CatalogSnapshot.snapshot(
    rules: { Rule },
    counts: { [string]: number }?,
    unlockedMap: { [string]: boolean }?
): { SnapshotRow }
    local rows: { SnapshotRow } = {}
    for _, rule in ipairs(rules) do
        local count = if type(counts) == "table" and type(counts[rule.Counter]) == "number"
            then counts[rule.Counter]
            else 0
        local progress = CatalogSnapshot.progress(rule, count)
        local unlocked = (type(unlockedMap) == "table" and unlockedMap[rule.Id] == true)
            or CatalogSnapshot.isUnlocked(rule, count)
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

return CatalogSnapshot
