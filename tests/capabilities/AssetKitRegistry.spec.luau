--!strict
-- Run headless: luau tests/capabilities/AssetKitRegistry.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Registry = require("../../src/framework/capabilities/AssetKit/shared/Registry")

-- Empty / nil config resolves cleanly with defaults.
local empty = Registry.resolve(nil)
Assert.deepEqual(empty.Models, {}, "nil config yields empty Models")
Assert.equal(empty.Anchored, true, "default Anchored is true")
Assert.equal(empty.CanCollide, true, "default CanCollide is true")

-- Valid numeric IDs, numeric strings, and rbxassetid:// URIs are normalized to numbers.
local resolved = Registry.resolve({
    AssetKit = {
        Anchored = false,
        CanCollide = false,
        Models = {
            Tree = 123456789,
            Crate = "987654321",
            Sword = "rbxassetid://555666777",
        },
    },
})
Assert.equal(resolved.Anchored, false, "Anchored override respected")
Assert.equal(resolved.CanCollide, false, "CanCollide override respected")
Assert.equal(Registry.getAssetId(resolved, "Tree"), 123456789, "numeric ID resolved")
Assert.equal(Registry.getAssetId(resolved, "Crate"), 987654321, "numeric string ID resolved")
Assert.equal(Registry.getAssetId(resolved, "Sword"), 555666777, "rbxassetid:// URI resolved")
Assert.equal(Registry.getAssetId(resolved, "Missing"), nil, "missing key returns nil")
Assert.equal(Registry.getAssetId(resolved, ""), nil, "empty key returns nil")

-- Invalid inputs are rejected.
local invalidCases: { any } = {
    "not a table",
    { AssetKit = "not a table" },
    { AssetKit = { Anchored = "yes" } },
    { AssetKit = { CanCollide = 1 } },
    { AssetKit = { Models = "bad" } },
    { AssetKit = { Models = { [""] = 123 } } },
    { AssetKit = { Models = { BadZero = 0 } } },
    { AssetKit = { Models = { BadNeg = -10 } } },
    { AssetKit = { Models = { BadFloat = 12.5 } } },
    { AssetKit = { Models = { BadStr = "rbxassetid://abc" } } },
    { AssetKit = { Models = { BadUri = "rbxassetid://0" } } },
    { AssetKit = { Models = { BadType = true } } },
}

for index, badConfig in ipairs(invalidCases) do
    local ok = pcall(function()
        Registry.resolve(badConfig)
    end)
    Assert.isTrue(not ok, `invalid case #{index} is rejected`)
end

print("AssetKit/Registry tests passed")
