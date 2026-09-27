--!strict
-- Pure milestone maths: which thresholds a counter passed between two readings, so
-- a milestone is reported exactly once, at the moment it is crossed.

local Milestones = {}

export type Thresholds = { number }

function Milestones.crossed(before: number, after: number, thresholds: Thresholds): { number }
    if type(before) ~= "number" or before ~= before then
        error("counters must be numbers", 2)
    end
    if type(after) ~= "number" or after ~= after then
        error("counters must be numbers", 2)
    end
    if type(thresholds) ~= "table" then
        error("thresholds must be a list", 2)
    end

    local sorted: { number } = table.clone(thresholds)
    for _, threshold in ipairs(sorted) do
        if type(threshold) ~= "number" or threshold ~= threshold or threshold % 1 ~= 0 or threshold <= 0 then
            error("a threshold must be a positive whole number", 2)
        end
    end
    table.sort(sorted)

    local passed: { number } = {}
    for _, threshold in ipairs(sorted) do
        if before < threshold and after >= threshold then
            table.insert(passed, threshold)
        end
    end
    return passed
end

return Milestones
