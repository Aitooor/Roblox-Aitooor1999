--!strict
-- Run headless: luau tests/capabilities/HudStats.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Stats = require("../../src/framework/capabilities/Hud/shared/Stats")

-- Nothing configured shows nothing, and that is valid.
Assert.equal(#Stats.normalise(nil), 0, "an unconfigured HUD shows no stats")

local stats = Stats.normalise({
    Hud = {
        Stats = {
            { Id = "coins", Source = "Economy" },
            { Id = "orbs", Source = "Progress", Counter = "orbs" },
        },
    },
})
Assert.equal(#stats, 2, "every configured stat is kept")
Assert.equal(stats[2].Counter, "orbs", "a counter is kept")
Assert.equal(stats[1].Counter, "coins", "a stat without a counter falls back to its id")

-- Values come from the right source.
local values = Stats.values(stats, 42, { orbs = 7 })
Assert.equal(values.coins, 42, "the balance comes from Economy")
Assert.equal(values.orbs, 7, "the counter comes from Progress")
Assert.equal(values.missing, nil, "and nothing else is invented")

-- A missing counter is a real zero, not a hole.
Assert.equal(Stats.values(stats, 0, {}).orbs, 0, "a counter nobody wrote reads as zero")

-- The client is only told when something actually changed.
Assert.isTrue(Stats.changed({}, { coins = 1 }), "a new value is a change")
Assert.isTrue(Stats.changed({ coins = 1 }, { coins = 2 }), "a different value is a change")
Assert.isTrue(not Stats.changed({ coins = 1 }, { coins = 1 }), "the same value is not")
Assert.isTrue(Stats.changed({ coins = 1 }, { coins = 1, orbs = 0 }), "a new stat is a change, even at zero")
Assert.isTrue(Stats.changed({ coins = 1 }, {}), "a dropped value is a change")

local function rejects(value: any): boolean
    local ok = pcall(function()
        Stats.normalise(value)
    end)
    return not ok
end

Assert.isTrue(rejects({ Hud = { Stats = { { Id = "x", Source = "Nowhere" } } } }), "an unknown source is refused")
Assert.isTrue(rejects({ Hud = { Stats = { { Source = "Economy" } } } }), "a stat needs an id")
Assert.isTrue(
    rejects({ Hud = { Stats = { { Id = "a", Source = "Economy" }, { Id = "a", Source = "Economy" } } } }),
    "two stats cannot share an id"
)

print("Hud/Stats tests passed")
