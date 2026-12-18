--!strict
-- Pure evaluation helpers for DungeonRuns: gating, scaling, clear tracking, and snapshots.

local Types = require("./StageTypes")

local StageEval = {}

function StageEval.canEnter(stage: Types.Stage, clearedMap: { [string]: boolean }, coins: number): (boolean, string?)
    local req = stage.Requires
    if req and not clearedMap[req] then
        return false, `Clear {req} first`
    end
    if coins < stage.EntryCost then
        return false, `Need {stage.EntryCost} coins`
    end
    return true, nil
end

function StageEval.scaleStats(stage: Types.Stage, baseHp: number, baseReward: number): Types.ScaledStats
    return {
        Hp = math.floor(baseHp * stage.HpMult + 0.5),
        Reward = math.floor(baseReward * stage.RewardMult + 0.5),
    }
end

function StageEval.recordClear(
    clearedMap: { [string]: boolean },
    bestTimes: { [string]: number },
    stageId: string,
    elapsedSeconds: number
): Types.ClearResult
    clearedMap[stageId] = true
    local time = math.max(0, elapsedSeconds)
    local prev = bestTimes[stageId]
    local isNewBest = prev == nil or time < prev
    if isNewBest then
        bestTimes[stageId] = time
    end
    return {
        StageId = stageId,
        BestTime = bestTimes[stageId],
        IsNewBest = isNewBest,
    }
end

function StageEval.snapshot(
    config: Types.Config,
    clearedMap: { [string]: boolean },
    bestTimes: { [string]: number },
    activeStageId: string?,
    coins: number
): Types.Snapshot
    local rows: { Types.StageRow } = {}
    for _, stage in ipairs(config.Stages) do
        local unlocked = if stage.Requires then clearedMap[stage.Requires] == true else true
        local ok, reason = StageEval.canEnter(stage, clearedMap, coins)
        table.insert(rows, {
            Id = stage.Id,
            Name = stage.Name,
            HpMult = stage.HpMult,
            RewardMult = stage.RewardMult,
            EntryCost = stage.EntryCost,
            Requires = stage.Requires,
            Unlocked = unlocked,
            Cleared = clearedMap[stage.Id] == true,
            BestTime = bestTimes[stage.Id],
            CanEnter = ok,
            Reason = reason,
        })
    end
    return {
        Stages = rows,
        ActiveStageId = activeStageId,
        Coins = coins,
    }
end

return StageEval
