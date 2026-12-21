--!strict
-- Headless spec for src/framework/core/Cleanup.lua

local Cleanup = require("../../src/framework/core/Cleanup")

local c = Cleanup.new()
local calls = {}

c:add(function()
    table.insert(calls, "fn")
end)

c:add({
    Disconnect = function()
        table.insert(calls, "disconnect")
    end,
})

c:add({
    Destroy = function()
        table.insert(calls, "destroy")
    end,
})

assert(c:count() == 3, "expected 3 tracked cleanup items")
c:cleanup()
assert(c:count() == 0, "expected 0 items after cleanup")
assert(#calls == 3, "expected 3 cleanup callbacks executed")
assert(calls[1] == "destroy" and calls[2] == "disconnect" and calls[3] == "fn", "expected LIFO order")

c:destroy()
print("cleanup.spec PASS")
