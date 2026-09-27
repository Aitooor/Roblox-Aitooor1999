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

print("Economy/Ledger tests passed")
