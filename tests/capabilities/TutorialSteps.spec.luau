--!strict
-- Run headless: luau tests/capabilities/TutorialSteps.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Steps = require("../../src/framework/capabilities/Tutorial/shared/Steps")

local function refuses(fn: () -> ()): boolean
    local ok = pcall(fn)
    return not ok
end

-- Default 30-second onboarding steps stand on their own.
local defaults = Steps.normalise(nil)
Assert.equal(#defaults, 3, "default onboarding has 3 steps")
Assert.equal(defaults[1].Id, "move", "first default step is move")

-- Evaluate progression from step 1 -> step 2 -> step 3 -> complete.
local p1 = Steps.evaluate(defaults, 0, false)
Assert.equal(p1.CurrentIndex, 1, "starts at step 1")
Assert.equal(p1.Completed, false, "not complete at 0")
Assert.isTrue(p1.Step ~= nil, "step 1 is present")
if p1.Step then
    Assert.equal(p1.Step.Id, "move", "current step is move")
end

-- Idempotent stepId advance: wrong stepId does not skip ahead.
local afterWrong = Steps.advance(defaults, 0, "menu")
Assert.equal(afterWrong, 0, "out-of-order stepId does not advance")

local afterMove = Steps.advance(defaults, 0, "move")
Assert.equal(afterMove, 1, "matching stepId advances to 1")
local p2 = Steps.evaluate(defaults, afterMove, false)
Assert.equal(p2.CurrentIndex, 2, "now at step 2")
Assert.isTrue(p2.Step ~= nil, "step 2 is present")
if p2.Step then
    Assert.equal(p2.Step.Id, "interact", "current step is interact")
end

-- Advancing without stepId advances the current step.
local afterInteract = Steps.advance(defaults, afterMove, nil)
Assert.equal(afterInteract, 2, "nil stepId advances to 2")

local afterMenu = Steps.advance(defaults, afterInteract, "menu")
Assert.equal(afterMenu, 3, "advances to 3")
Assert.isTrue(Steps.isComplete(defaults, afterMenu, false), "tutorial is complete after final step")
Assert.equal(Steps.advance(defaults, afterMenu, nil), 3, "advancing past final step clamps at total")

-- Dismissing marks the tutorial complete immediately.
local dismissed = Steps.evaluate(defaults, 0, true)
Assert.isTrue(dismissed.Completed, "dismissed tutorial is complete")
Assert.isTrue(dismissed.Dismissed, "dismissed flag is true")
Assert.equal(dismissed.Step, nil, "no active step when dismissed")

-- Custom steps via Config.Tutorial.Steps.
local custom = Steps.normalise({
    Tutorial = {
        Steps = {
            { Id = "alpha", Title = "First", Description = "Do first thing." },
            { Id = "beta", Title = "Second" },
        },
    },
})
Assert.equal(#custom, 2, "custom steps count matches")
Assert.equal(custom[2].Description, "Second", "missing Description falls back to Title")

-- Invalid configs are refused.
Assert.isTrue(
    refuses(function()
        Steps.normalise({ Tutorial = "bad" })
    end),
    "non-table Config.Tutorial is refused"
)
Assert.isTrue(
    refuses(function()
        Steps.normalise({ Tutorial = { Steps = { { Id = "" } } } })
    end),
    "empty step Id is refused"
)
Assert.isTrue(
    refuses(function()
        Steps.normalise({ Tutorial = { Steps = { { Id = "dup" }, { Id = "dup" } } } })
    end),
    "duplicate step Ids are refused"
)

print("Tutorial/Steps tests passed")
