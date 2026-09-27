--!strict
-- Run headless: luau tests/core/Capability.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Capability = require("../../src/framework/core/Capability")

local function ids(definitions: { Capability.Composition }): string
    local order = Capability.order(definitions)
    local names: { string } = {}
    for _, definition in ipairs(order) do
        table.insert(names, definition.Id)
    end
    return table.concat(names, ",")
end

-- A dependency boots before its dependent, regardless of manifest order.
Assert.equal(
    ids({
        { Id = "B", Depends = { "A" } },
        { Id = "A" },
    }),
    "A,B",
    "dependency boots first"
)

-- Independent capabilities fall back to Priority, then to id order.
Assert.equal(
    ids({
        { Id = "C", Priority = 20 },
        { Id = "A", Priority = 10 },
        { Id = "B", Priority = 10 },
    }),
    "A,B,C",
    "priority then id order"
)

-- Validation catches duplicates, unknown ids, missing dependencies and cycles.
Assert.notNil(Capability.validate({ { Id = "A" }, { Id = "A" } }), "duplicate id is invalid")
Assert.notNil(Capability.validate({ { Id = "A", Depends = { "Z" } } }), "missing dependency is invalid")
Assert.equal(Capability.validate({ { Id = "A" }, { Id = "B", Depends = { "A" } } }), nil, "valid composition")

local ok, message = pcall(function()
    Capability.order({ { Id = "A", Depends = { "B" } }, { Id = "B", Depends = { "A" } } })
end)
Assert.isTrue(not ok, "a cycle throws")
Assert.isTrue(string.find(tostring(message), "cycle") ~= nil, "the cycle error names the problem")

-- resolveModule: an unknown id must fail fast with a message naming it.
local missingOk, missingMessage = pcall(function()
    Capability.resolveModule(function()
        return nil
    end, "Ghost")
end)
Assert.isTrue(not missingOk, "unknown id throws")
Assert.isTrue(string.find(tostring(missingMessage), "Ghost") ~= nil, "the unknown-id error names the capability")

-- resolveModule: a module whose Id is not the folder id is a composition bug.
local mismatchOk, mismatchMessage = pcall(function()
    Capability.resolveModule(function()
        return { Id = "Bar", Init = function() end }
    end, "Foo")
end)
Assert.isTrue(not mismatchOk, "an Id mismatch throws")
Assert.isTrue(string.find(tostring(mismatchMessage), "Foo") ~= nil, "the mismatch error names the resolved id")

-- resolveModule: a module without Init does not satisfy the realm contract.
local noInitOk = pcall(function()
    Capability.resolveModule(function()
        return { Id = "Foo" }
    end, "Foo")
end)
Assert.isTrue(not noInitOk, "a module without Init throws")

-- resolveModule: the happy path returns the module unchanged.
local part = Capability.resolveModule(function()
    return { Id = "Foo", Init = function() end }
end, "Foo")
Assert.equal(part.Id, "Foo", "resolveModule returns the part")

print("core/Capability tests passed")
