--!strict
-- Run headless: luau tests/capabilities/ProgressMilestones.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Milestones = require("../../src/framework/capabilities/Progress/shared/Milestones")

local thresholds = { 1, 10, 100 }

Assert.equal(#Milestones.crossed(0, 0, thresholds), 0, "no movement crosses nothing")
Assert.equal(Milestones.crossed(0, 1, thresholds)[1], 1, "the first orb crosses the first milestone")

local many = Milestones.crossed(9, 11, thresholds)
Assert.equal(#many, 1, "one threshold between 9 and 11")
Assert.equal(many[1], 10, "and it is the tenth")

local jump = Milestones.crossed(0, 100, thresholds)
Assert.equal(#jump, 3, "a big jump crosses every threshold")
Assert.equal(jump[1], 1, "in ascending order")

-- A threshold is crossed exactly once, at the moment it is passed.
Assert.equal(#Milestones.crossed(10, 10, thresholds), 0, "standing on a threshold crosses nothing")
Assert.equal(#Milestones.crossed(10, 9, thresholds), 0, "going backwards crosses nothing")

-- Thresholds are sorted before use, so the caller's order does not matter.
local unsorted = Milestones.crossed(0, 100, { 100, 1, 10 })
Assert.equal(unsorted[1], 1, "an unsorted threshold list is still ascending")

local function rejects(before: any, after: any, list: any): boolean
    local ok = pcall(function()
        Milestones.crossed(before, after, list)
    end)
    return not ok
end

Assert.isTrue(rejects(0, 1, "nope"), "a non-list threshold set is rejected")
Assert.isTrue(rejects(0, 1, { 0 }), "a zero threshold is rejected")
Assert.isTrue(rejects(0, 1, { 1.5 }), "a fractional threshold is rejected")

print("Progress/Milestones tests passed")
