--!strict
-- Evaluates quest progress, claim eligibility, and deterministic client snapshots.

local Types = require("./Types")

local Evaluator = {}

function Evaluator.progress(quest: Types.Quest, count: number): number
    if type(count) ~= "number" or count ~= count or count <= 0 then
        return 0
    end
    return math.min(math.floor(count), quest.Target)
end

function Evaluator.canClaim(quest: Types.Quest, count: number, claimed: boolean): (boolean, string?)
    if claimed then
        return false, "already claimed"
    end
    if Evaluator.progress(quest, count) < quest.Target then
        return false, "quest not complete"
    end
    return true, nil
end

function Evaluator.snapshot(
    quests: { Types.Quest },
    counts: { [string]: number },
    claimedMap: { [string]: boolean }
): { Types.Row }
    local rows: { Types.Row } = {}
    for _, quest in ipairs(quests) do
        local rawCount = counts[quest.Counter] or 0
        local current = Evaluator.progress(quest, rawCount)
        local isClaimed = claimedMap[quest.Id] == true
        local claimable = Evaluator.canClaim(quest, current, isClaimed)
        table.insert(rows, {
            Id = quest.Id,
            Title = quest.Title,
            Counter = quest.Counter,
            Progress = current,
            Target = quest.Target,
            RewardCoins = quest.RewardCoins,
            Claimed = isClaimed,
            Claimable = claimable,
        })
    end
    return rows
end

return Evaluator
