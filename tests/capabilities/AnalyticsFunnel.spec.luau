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

-- The step names a signal maps to are resolved and validated against the funnel.
local resolved = Funnel.resolve(nil)
Assert.equal(resolved.Name, "Main", "a name has a default")
Assert.equal(resolved.Steps.Join, resolved.Funnel[1], "join is the funnel's first step by default")
Assert.equal(resolved.Steps.FirstCollectable, "first_collectable", "with a default step name")

local configured = Funnel.resolve({
    Analytics = {
        Name = "OrbRush",
        Funnel = { "start", "orb", "buy" },
        Steps = { Join = "start", FirstCollectable = "orb", Shop = "buy" },
    },
})
Assert.equal(configured.Name, "OrbRush", "the name is read")
Assert.equal(configured.Steps.Shop, "buy", "the step names are read")

-- A step that is not in the funnel would report a step nobody measures.
local function resolveRejects(value: any): boolean
    local ok = pcall(function()
        Funnel.resolve(value)
    end)
    return not ok
end

Assert.isTrue(
    resolveRejects({ Analytics = { Funnel = { "a", "b" }, Steps = { Shop = "nowhere" } } }),
    "a step outside the funnel is refused"
)

-- A custom funnel must name its own steps, or the defaults would report nothing.
Assert.isTrue(
    resolveRejects({ Analytics = { Funnel = { "join", "bought" } } }),
    "a custom funnel without Steps is refused, because the defaults are not in it"
)

print("Analytics/Funnel tests passed")
