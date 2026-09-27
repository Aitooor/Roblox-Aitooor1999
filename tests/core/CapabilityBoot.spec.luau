--!strict
-- Run headless: luau tests/core/CapabilityBoot.spec.luau
-- Boot orchestration is pure: it can be exercised with fake capabilities, so the
-- failure-isolation rule (spec §5.2.6) is actually covered.

local Assert = require("../../src/test/testkit/Assert")
local Capability = require("../../src/framework/core/Capability")

local function fakeLogger(): { errors: { string }, error: (any, string) -> () }
    local logger = { errors = {} }
    function logger:error(message: string)
        table.insert(self.errors, message)
    end
    return logger
end

-- Boot orders by dependency, exposes Init's return value, and skips a capability
-- whose Init throws (its Start must not run either).
local events: { string } = {}
local logger = fakeLogger()
local apis = Capability.boot({
    {
        Id = "B",
        Depends = { "A" },
        Init = function()
            table.insert(events, "B.init")
        end,
        Start = function()
            table.insert(events, "B.start")
        end,
    },
    {
        Id = "A",
        Init = function()
            table.insert(events, "A.init")
            return { answer = 42 }
        end,
        Start = function()
            table.insert(events, "A.start")
        end,
    },
    {
        Id = "C",
        Init = function()
            error("boom")
        end,
        Start = function()
            table.insert(events, "C.start")
        end,
    },
}, { Logger = logger })

Assert.equal(table.concat(events, ","), "A.init,B.init,A.start,B.start", "dependency order, C skipped")
Assert.equal(apis.A.answer, 42, "Init's return value is exposed through get(id)")
Assert.equal(apis.C, nil, "a capability whose Init failed exposes no API")
Assert.equal(#logger.errors, 1, "the failure is reported once")
Assert.isTrue(string.find(logger.errors[1], "C") ~= nil, "the report names the capability")

-- A capability whose Start throws does not stop the rest.
local events2: { string } = {}
local logger2 = fakeLogger()
Capability.boot({
    {
        Id = "A",
        Init = function() end,
        Start = function()
            error("start boom")
        end,
    },
    {
        Id = "B",
        Init = function() end,
        Start = function()
            table.insert(events2, "B.start")
        end,
    },
}, { Logger = logger2 })

Assert.equal(events2[1], "B.start", "a failing Start does not stop the rest")
Assert.equal(#logger2.errors, 1, "the Start failure is reported")

-- Boot without a logger still isolates failures instead of throwing.
local apis3 = Capability.boot({
    { Id = "A", Init = function() end },
    {
        Id = "B",
        Init = function()
            error("boom")
        end,
    },
}, {})
Assert.notNil(apis3.A, "A booted")
Assert.equal(apis3.B, nil, "B skipped without a logger")

-- A descriptor-only capability boots (it just has nothing to run) and exposes nothing.
local apis4 = Capability.boot({
    { Id = "Silent" },
    {
        Id = "Talker",
        Init = function()
            return { ok = true }
        end,
    },
}, {})
Assert.notNil(apis4.Talker, "a capability with Init still boots")
Assert.equal(apis4.Silent, nil, "a descriptor-only capability exposes no API")

-- Start receives the API that Init returned.
local seenApi: any = nil
Capability.boot({
    {
        Id = "A",
        Init = function()
            return { value = 7 }
        end,
        Start = function(_, api: any)
            seenApi = api
        end,
    },
}, {})
Assert.equal(seenApi.value, 7, "Start receives Init's API")

-- A capability whose dependency failed to Init is skipped too, instead of being
-- handed a context whose other capability is missing.
local logger3 = fakeLogger()
local ran: { string } = {}
Capability.boot({
    {
        Id = "A",
        Init = function()
            error("A is broken")
        end,
    },
    {
        Id = "B",
        Depends = { "A" },
        Init = function()
            table.insert(ran, "B.init")
        end,
    },
    {
        Id = "C",
        Init = function()
            table.insert(ran, "C.init")
        end,
    },
}, { Logger = logger3 })

Assert.equal(#ran, 1, "only the independent capability ran")
Assert.equal(ran[1], "C.init", "the dependent was skipped")
Assert.equal(#logger3.errors, 2, "both the failure and the skip are reported")
Assert.isTrue(string.find(logger3.errors[2], "B") ~= nil, "the skip names the dependent")

-- Destroy runs in **boot** order reversed — not the manifest's order — so whatever was
-- built last goes first, and one failure does not stop the rest.
local order: { string } = {}
local logger4 = fakeLogger()
local destroyed = {
    -- Deliberately listed out of order, with priorities that decide the boot order.
    {
        Id = "Late",
        Priority = 30,
        Init = function() end,
        Destroy = function()
            table.insert(order, "Late")
        end,
    },
    {
        Id = "Early",
        Priority = 10,
        Init = function() end,
        Destroy = function()
            table.insert(order, "Early")
        end,
    },
    {
        Id = "Mid",
        Priority = 20,
        Init = function() end,
        Destroy = function()
            table.insert(order, "Mid")
            error("Mid is stuck")
        end,
    },
}
Capability.destroy(destroyed, { Logger = logger4 }, {})

Assert.equal(table.concat(order, ","), "Late,Mid,Early", "reverse boot order, none skipped")
Assert.equal(#logger4.errors, 1, "the stuck one is reported")

print("core/CapabilityBoot tests passed")
