--!strict
-- Run headless: luau tests/capabilities/PersistenceBackend.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Backend = require("../../src/framework/capabilities/Persistence/shared/Backend")

-- Automatic (the default): use Roblox when it works, keep playing when it does not.
local healthy = Backend.resolve("Auto", { ok = true })
Assert.equal(healthy.name, "DataStore", "a healthy DataStore is used")
Assert.equal(healthy.reason, nil, "and there is nothing to explain")

local degraded = Backend.resolve("Auto", { ok = false, error = "API access is not enabled" })
Assert.equal(degraded.name, "Memory", "an unhealthy DataStore falls back to memory")
Assert.isTrue(string.find(degraded.reason or "", "API access") ~= nil, "the reason names the failure")

-- The default setting is automatic, so nobody has to configure anything.
Assert.equal(Backend.resolve(nil, { ok = true }).name, "DataStore", "an unset setting is automatic")

-- An explicit request fails loudly instead of silently degrading.
local function rejects(setting: any, probe: any): boolean
    local ok = pcall(function()
        Backend.resolve(setting, probe)
    end)
    return not ok
end

Assert.isTrue(rejects("DataStore", { ok = false, error = "outage" }), "an explicit DataStore refuses to degrade")
Assert.equal(Backend.resolve("Memory", { ok = false }).name, "Memory", "memory can be forced")
Assert.isTrue(rejects("Nonsense", { ok = true }), "an unknown setting is rejected")

print("Persistence/Backend tests passed")
