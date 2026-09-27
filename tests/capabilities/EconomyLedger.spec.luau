--!strict
-- Run headless: luau tests/capabilities/EconomyLedger.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Ledger = require("../../src/framework/capabilities/Economy/shared/Ledger")

Assert.equal(Ledger.apply(0, 5), 5, "granting adds")
Assert.equal(Ledger.apply(10, -4), 6, "spending subtracts")
Assert.equal(Ledger.apply(10, 0), 10, "a zero delta changes nothing")

local function rejects(balance: any, delta: any): boolean
    local ok = pcall(function()
        Ledger.apply(balance, delta)
    end)
    return not ok
end

Assert.isTrue(rejects(10, -11), "spending more than the balance is rejected")
Assert.isTrue(rejects(0, 1.5), "a fractional delta is rejected")
Assert.isTrue(rejects(0, 0 / 0), "a nan delta is rejected")
Assert.isTrue(rejects(-1, 1), "a negative balance is rejected")
Assert.isTrue(rejects("10", 1), "a non-numeric balance is rejected")

-- A large but sane grant is still exact.
Assert.equal(Ledger.apply(1000000, 250000), 1250000, "large amounts stay exact")

-- A multiplier only ever helps a grant, never a spend, and stays whole.
Assert.equal(Ledger.apply(10, 5, 2), 20, "a grant is multiplied")
Assert.equal(Ledger.apply(10, -5, 2), 5, "a spend is not multiplied")
Assert.equal(Ledger.apply(10, 3, 1), 13, "a multiplier of one changes nothing")
Assert.equal(Ledger.apply(10, 3, 1.5), 15, "a fractional multiplier rounds to a whole amount")
Assert.equal(Ledger.apply(10, 0, 5), 10, "a zero grant stays zero")

local function rejectsMultiplier(value: any): boolean
    local ok = pcall(function()
        Ledger.apply(0, 10, value)
    end)
    return not ok
end

Assert.isTrue(rejectsMultiplier(0.5), "a multiplier below one is refused")
Assert.isTrue(rejectsMultiplier(-1), "a negative multiplier is refused")

-- Two multipliers compose: a pass and a rebirth must not cancel each other out.
Assert.equal(Ledger.apply(0, 10, 2 * 4), 80, "a x2 pass and a x4 rebirth give x8")

print("Economy/Ledger tests passed")
