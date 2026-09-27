--!strict
-- Run headless: luau tests/core/Manifest.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Manifest = require("../../src/framework/core/Manifest")

local parsed = Manifest.require({ Name = "demo", Capabilities = { "A", "B" } })
Assert.equal(parsed.name, "demo", "name is read")
Assert.equal(parsed.capabilities[1], "A", "first capability")
Assert.equal(parsed.capabilities[2], "B", "second capability")

local function rejects(value: any): boolean
    local ok = pcall(function()
        Manifest.require(value)
    end)
    return not ok
end

Assert.isTrue(rejects(nil), "nil manifest is rejected")
Assert.isTrue(rejects({ Capabilities = { "A" } }), "missing name is rejected")
Assert.isTrue(rejects({ Name = "demo" }), "missing capabilities is rejected")
Assert.isTrue(rejects({ Name = "demo", Capabilities = { "A", 2 } }), "non-string capability is rejected")

print("core/Manifest tests passed")
