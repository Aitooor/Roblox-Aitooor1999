--!strict
-- Run headless: luau tests/capabilities/RebirthPrestige.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Prestige = require("../../src/framework/capabilities/Rebirth/shared/Prestige")

-- A default ladder, so a game that says nothing still has a prestige loop.
local levels = Prestige.levels(nil)
Assert.isTrue(#levels >= 3, "there is a default ladder")
Assert.equal(levels[1].Multiplier, 2, "the first rebirth doubles")
Assert.isTrue(levels[2].Coins > levels[1].Coins, "and the next one costs more")

-- The next rebirth, and whether it is affordable.
Assert.equal(Prestige.next(levels, 0).Index, 1, "the first rebirth is next")
Assert.isTrue(Prestige.available(levels, 0, levels[1].Coins), "exactly enough is enough")
Assert.isTrue(not Prestige.available(levels, 0, levels[1].Coins - 1), "one short is not")
Assert.equal(Prestige.next(levels, #levels), nil, "and the ladder ends")

-- The multiplier grows with the ladder, and is 1 before any rebirth.
Assert.equal(Prestige.multiplier(levels, 0), 1, "no rebirth, no multiplier")
Assert.equal(Prestige.multiplier(levels, 1), levels[1].Multiplier, "the first rebirth's multiplier")
Assert.isTrue(Prestige.multiplier(levels, 3) > Prestige.multiplier(levels, 2), "and it grows")

-- What a rebirth zeroes, and what it must never touch. What must survive is the **game's**
-- declaration plus the framework's own counter; the framework never names a game's counter.
local configured = {
    Rebirth = {
        Reset = { "upgrade_Speed", "coins_earned", "rebirth_count" },
        Keep = { "my_best_round" },
    },
}
local resettable = Prestige.resettable(configured)
Assert.isTrue(table.find(resettable, "upgrade_Speed") ~= nil, "an upgrade level resets")
Assert.isTrue(table.find(resettable, "rebirth_count") == nil, "but the framework's counter never does")
Assert.isTrue(table.find(Prestige.KEEP, "rebirth_count") ~= nil, "which the keep list says explicitly")
Assert.isTrue(not Prestige.resettable(nil)[1] and #Prestige.resettable(nil) == 0, "nothing configured, nothing reset")

-- The balance is not a counter, and asking to reset it is a mistake worth refusing.
local function rejects(value: any): boolean
    local ok = pcall(function()
        Prestige.levels(value)
    end)
    return not ok
end

local function rejectsReset(value: any): boolean
    local ok = pcall(function()
        Prestige.resettable(value)
    end)
    return not ok
end

Assert.isTrue(rejectsReset({ Rebirth = { Reset = { "coins" } } }), "a rebirth must not be asked to reset the balance")

-- The decision is pure: a refusal plans no reset at all.
local denied = Prestige.plan(levels, resettable, 0, levels[1].Coins - 1)
Assert.isTrue(not denied.Ok, "one coin short is refused")
Assert.equal(denied.Reason, "not enough coins", "with a reason")
Assert.equal(denied.Plan, nil, "and nothing to apply")

local allowed = Prestige.plan(levels, resettable, 0, levels[1].Coins)
Assert.isTrue(allowed.Ok, "enough coins is allowed")
Assert.equal(allowed.Plan.Count, 1, "and takes the first rung")
Assert.equal(allowed.Plan.Multiplier, levels[1].Multiplier, "granting its multiplier")
Assert.isTrue(not table.find(allowed.Plan.Resets, "rebirth_count"), "while never resetting the count")

local topped = Prestige.plan(levels, resettable, #levels, 10 ^ 12)
Assert.isTrue(not topped.Ok, "and a finished ladder is refused")
Assert.equal(topped.Reason, "no rebirth left", "with its own reason")

Assert.isTrue(rejects({ Rebirth = { Levels = { { Coins = 0, Multiplier = 2 } } } }), "a zero cost is refused")
Assert.isTrue(
    rejects({ Rebirth = { Levels = { { Coins = 100, Multiplier = 1 } } } }),
    "a multiplier of one is not a rebirth"
)
Assert.isTrue(
    rejects({ Rebirth = { Levels = { { Coins = 100, Multiplier = 2 }, { Coins = 50, Multiplier = 3 } } } }),
    "a ladder that gets cheaper is refused"
)
Assert.isTrue(rejects({ Rebirth = { Levels = "nope" } }), "a non-list ladder is refused")

print("Rebirth/Prestige tests passed")
