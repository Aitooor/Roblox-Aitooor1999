--!strict
-- Sanity checks for the test harness itself.
-- Run headless: luau tests/core/Assert.spec.luau

local Assert = require("../../src/test/testkit/Assert")

Assert.equal(1 + 1, 2, "equal passes on equal values")
Assert.isTrue(true, "isTrue passes on true")
Assert.notNil("value", "notNil passes on a value")
Assert.deepEqual({ a = 1, b = 2 }, { a = 1, b = 2 }, "deepEqual passes on equal tables")

local function didThrow(fn: () -> ()): boolean
    local ok = pcall(fn)
    return not ok
end

Assert.isTrue(
    didThrow(function()
        Assert.equal(1, 2, "boom")
    end),
    "equal throws on different values"
)

Assert.isTrue(
    didThrow(function()
        Assert.deepEqual({ a = 1 }, { a = 1, b = 2 }, "boom")
    end),
    "deepEqual throws on extra keys"
)

print("Assert tests passed")
