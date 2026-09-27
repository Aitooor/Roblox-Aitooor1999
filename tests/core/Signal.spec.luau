--!strict
-- Run headless: luau tests/core/Signal.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Signal = require("../../src/framework/core/Signal")

local signal = Signal.new()
local seen: { number } = {}
local first = signal:connect(function(value: number)
    table.insert(seen, value)
end)

signal:fire(1)
signal:fire(2)
Assert.equal(#seen, 2, "handler called twice")
Assert.equal(seen[1], 1, "first payload")
Assert.equal(seen[2], 2, "second payload")

first:Disconnect()
signal:fire(3)
Assert.equal(#seen, 2, "handler not called after disconnect")

-- A handler may disconnect itself while firing without breaking the loop.
local hits = 0
local selfConnection: any = nil
selfConnection = signal:connect(function()
    hits += 1
    selfConnection:Disconnect()
end)
signal:fire("a")
signal:fire("b")
Assert.equal(hits, 1, "self-disconnecting handler fired once")

print("core/Signal tests passed")
