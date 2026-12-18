--!strict
-- Index: collection book config normalisation, discovery and snapshots.

local Eval = require("./IndexEval")
local Types = require("./IndexTypes")

export type Config = Types.Config
export type Milestone = Types.Milestone

local Index = {}

local DEFAULTS: Types.Config = {
    Entries = {
        { Id = "slime", Title = "Slime", Category = "Enemies", Rarity = "Common" },
        { Id = "wolf", Title = "Wolf", Category = "Enemies", Rarity = "Rare" },
        { Id = "dragon", Title = "Dragon", Category = "Enemies", Rarity = "Legendary" },
    },
    Milestones = {
        { Id = "first", Label = "First Find", RequiredCount = 1, RewardCoins = 50 },
        { Id = "all", Label = "Completionist", RequiredCount = 3, RewardCoins = 500 },
    },
}

function Index.normalise(config: any): Types.Config
    if type(config) ~= "table" then
        return DEFAULTS
    end
    local entries: { Types.Entry } = {}
    local seen: { [string]: boolean } = {}
    for _, raw: any in ipairs((config.Entries or {}) :: { any }) do
        if type(raw.Id) == "string" and raw.Id ~= "" and not seen[raw.Id] then
            seen[raw.Id] = true
            table.insert(entries, {
                Id = raw.Id,
                Title = tostring(raw.Title or raw.Id),
                Category = tostring(raw.Category or "General"),
                Rarity = tostring(raw.Rarity or "Common"),
            })
        end
    end
    local milestones: { Types.Milestone } = {}
    for _, raw: any in ipairs((config.Milestones or {}) :: { any }) do
        if type(raw.Id) == "string" and raw.Id ~= "" then
            table.insert(milestones, {
                Id = raw.Id,
                Label = tostring(raw.Label or raw.Id),
                RequiredCount = math.max(0, math.floor(tonumber(raw.RequiredCount) or 1)),
                RewardCoins = math.max(0, math.floor(tonumber(raw.RewardCoins) or 0)),
            })
        end
    end
    return { Entries = entries, Milestones = milestones }
end

Index.discover = Eval.discover
Index.completion = Eval.completion
Index.canClaimMilestone = Eval.canClaimMilestone

function Index.findMilestone(config: Types.Config, id: string): Types.Milestone?
    for _, milestone in ipairs(config.Milestones) do
        if milestone.Id == id then
            return milestone
        end
    end
    return nil
end

function Index.snapshot(
    config: Types.Config,
    discovered: { [string]: boolean },
    claimed: { [string]: boolean }
): Types.Snapshot
    local completion = Eval.completion(config, discovered)
    local entries = {}
    for _, entry in ipairs(config.Entries) do
        table.insert(entries, {
            Id = entry.Id,
            Title = entry.Title,
            Category = entry.Category,
            Rarity = entry.Rarity,
            Discovered = discovered[entry.Id] == true,
        })
    end
    local rows: { Types.Row } = {}
    for _, m in ipairs(config.Milestones) do
        table.insert(rows, {
            Id = m.Id,
            Label = m.Label,
            RequiredCount = m.RequiredCount,
            RewardCoins = m.RewardCoins,
            Claimed = claimed[m.Id] == true,
            Claimable = (Eval.canClaimMilestone(m, completion.Discovered, claimed)),
        })
    end
    return { Completion = completion, Entries = entries, Milestones = rows }
end

return Index
