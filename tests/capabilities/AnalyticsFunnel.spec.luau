--!strict
-- Run headless: luau tests/capabilities/AnalyticsFunnel.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Funnel = require("../../src/framework/capabilities/Analytics/shared/Funnel")

local steps = Funnel.normalise(nil)
Assert.equal(steps[1], "join", "the default funnel starts at join")
Assert.equal(#steps, 4, "and has its default steps")

local custom = Funnel.normalise({ Analytics = { Funnel = { "join", "shop", "purchase" } } })
Assert.equal(#custom, 3, "a configured funnel is used as given")
Assert.equal(Funnel.index(custom, "shop"), 2, "a step knows its position")
Assert.equal(Funnel.index(custom, "nope"), nil, "an unknown step has no position")

local function rejects(value: any): boolean
    local ok = pcall(function()
        Funnel.normalise(value)
    end)
    return not ok
end

Assert.isTrue(rejects({ Analytics = { Funnel = { "join", "join" } } }), "a duplicate step is refused")
Assert.isTrue(rejects({ Analytics = { Funnel = { "" } } }), "an empty step is refused")
Assert.isTrue(rejects({ Analytics = { Funnel = "join" } }), "a non-list funnel is refused")

print("Analytics/Funnel tests passed")
