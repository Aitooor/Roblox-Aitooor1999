--!strict
-- Run headless: luau tests/capabilities/FeedbackToasts.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Toasts = require("../../src/framework/capabilities/Feedback/shared/Toasts")

local queue = Toasts.new({ capacity = 2, ttl = 3 })

local first = queue:push("first")
queue:push("second")
queue:push("third")

local active = queue:active()
Assert.equal(#active, 2, "the queue never exceeds its capacity")
Assert.equal(active[1].text, "third", "newest first")
Assert.equal(active[2].text, "second", "the oldest was dropped")
Assert.isTrue(first ~= queue:push("fourth"), "ids are unique")
Assert.equal(queue:active()[1].text, "fourth", "the newest push is on top")

-- Ticking expires toasts.
queue:tick(2.5)
Assert.equal(#queue:active(), 2, "still alive before the ttl")
queue:tick(10)
Assert.equal(#queue:active(), 0, "everything expired")

-- The oldest expires first: a toast pushed later has more time left.
local stagger = Toasts.new({ capacity = 3, ttl = 3 })
stagger:push("older")
stagger:tick(2)
stagger:push("newer")
stagger:tick(1.5)
local survivors = stagger:active()
Assert.equal(#survivors, 1, "the older expired first")
Assert.equal(survivors[1].text, "newer", "the newer survives")

-- A rejected tick (0 or negative) does not expire anything.
queue:push("kept")
queue:tick(0)
Assert.equal(#queue:active(), 1, "a zero tick expires nothing")

-- Invalid options are rejected.
local function rejects(options: any): boolean
    local ok = pcall(function()
        Toasts.new(options)
    end)
    return not ok
end

Assert.isTrue(rejects({ capacity = 0, ttl = 3 }), "a zero capacity is rejected")
Assert.isTrue(rejects({ capacity = 2, ttl = 0 }), "a zero ttl is rejected")

print("Feedback/Toasts tests passed")
