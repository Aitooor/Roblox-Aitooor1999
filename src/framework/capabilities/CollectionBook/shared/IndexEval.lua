--!strict
-- IndexEval: pure discovery, completion and milestone evaluation.

local Types = require("./IndexTypes")

local IndexEval = {}

function IndexEval.discover(discovered: { [string]: boolean }, entryId: string): boolean
    if entryId == "" or discovered[entryId] then
        return false
    end
    discovered[entryId] = true
    return true
end

function IndexEval.completion(config: Types.Config, discovered: { [string]: boolean }): Types.Completion
    local found = 0
    for _, entry in ipairs(config.Entries) do
        if discovered[entry.Id] then
            found += 1
        end
    end
    local total = #config.Entries
    local percent = if total > 0 then math.floor(found / total * 1000 + 0.5) / 10 else 0
    return { Discovered = found, Total = total, Percent = percent }
end

function IndexEval.canClaimMilestone(
    milestone: Types.Milestone,
    count: number,
    claimed: { [string]: boolean }
): (boolean, string?)
    if claimed[milestone.Id] then
        return false, "already claimed"
    end
    if count < milestone.RequiredCount then
        return false, "not enough discoveries"
    end
    return true, nil
end

return IndexEval
