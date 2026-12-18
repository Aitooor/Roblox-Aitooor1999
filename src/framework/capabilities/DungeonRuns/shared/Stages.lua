--!strict
-- DungeonRuns: difficulty stage definitions, config normalisation, and pure run helpers.

local StageEval = require("./StageEval")
local Types = require("./StageTypes")

export type Stage = Types.Stage
export type Config = Types.Config
export type ScaledStats = Types.ScaledStats
export type ClearResult = Types.ClearResult
export type StageRow = Types.StageRow
export type Snapshot = Types.Snapshot

local DEFAULT_STAGES: { Stage } = {
    { Id = "Normal", Name = "Normal", HpMult = 1, RewardMult = 1, EntryCost = 0, Requires = nil },
    { Id = "Hard", Name = "Hard", HpMult = 2, RewardMult = 2.2, EntryCost = 100, Requires = nil },
    { Id = "Nightmare", Name = "Nightmare", HpMult = 4, RewardMult = 5, EntryCost = 500, Requires = "Normal" },
    { Id = "Hell", Name = "Hell", HpMult = 8, RewardMult = 12, EntryCost = 1500, Requires = "Nightmare" },
}

local Stages = {}

local function num(value: any, fallback: number, min: number): number
    if type(value) == "number" and value == value and value >= min then
        return value
    end
    return fallback
end

function Stages.normalise(config: any): Config
    local raw: any = if type(config) == "table" and type(config.DungeonRuns) == "table" then config.DungeonRuns else {}
    local list: { Stage } = {}
    local source: { any } = if type(raw.Stages) == "table" and #raw.Stages > 0 then raw.Stages else DEFAULT_STAGES
    for _, entry in ipairs(source) do
        if type(entry) == "table" and type(entry.Id) == "string" and entry.Id ~= "" then
            table.insert(list, {
                Id = entry.Id,
                Name = if type(entry.Name) == "string" then entry.Name else entry.Id,
                HpMult = num(entry.HpMult, 1, 0.1),
                RewardMult = num(entry.RewardMult, 1, 0.1),
                EntryCost = num(entry.EntryCost, 0, 0),
                Requires = if type(entry.Requires) == "string" and entry.Requires ~= "" then entry.Requires else nil,
            })
        end
    end
    if #list == 0 then
        list = table.clone(DEFAULT_STAGES)
    end
    return {
        Stages = list,
        BaseHp = num(raw.BaseHp, 100, 1),
        BaseReward = num(raw.BaseReward, 50, 0),
    }
end

function Stages.find(config: Config, stageId: string): Stage?
    for _, stage in ipairs(config.Stages) do
        if stage.Id == stageId then
            return stage
        end
    end
    return nil
end

Stages.canEnter = StageEval.canEnter
Stages.scaleStats = StageEval.scaleStats
Stages.recordClear = StageEval.recordClear
Stages.snapshot = StageEval.snapshot

return Stages
