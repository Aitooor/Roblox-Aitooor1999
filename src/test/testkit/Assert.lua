--!strict
-- Dependency-free assertion helpers for headless pure-logic tests.
-- Deliberately free of Roblox API so tests run under the `luau` CLI.

local Assert = {}

local function render(value: any): string
    if type(value) == "string" then
        return `"{value}"`
    end
    return tostring(value)
end

function Assert.equal(actual: any, expected: any, label: string)
    if actual ~= expected then
        error(`{label}: expected {render(expected)}, got {render(actual)}`, 2)
    end
end

function Assert.isTrue(value: any, label: string)
    if value ~= true then
        error(`{label}: expected true, got {render(value)}`, 2)
    end
end

function Assert.notNil(value: any, label: string)
    if value == nil then
        error(`{label}: expected a value, got nil`, 2)
    end
end

-- Shallow structural comparison: keys and nested tables are compared by value.
function Assert.deepEqual(actual: any, expected: any, label: string)
    if type(actual) ~= "table" or type(expected) ~= "table" then
        Assert.equal(actual, expected, label)
        return
    end
    for key, expectedValue in pairs(expected) do
        Assert.deepEqual(actual[key], expectedValue, `{label}.{render(key)}`)
    end
    for key in pairs(actual) do
        if expected[key] == nil then
            error(`{label}: unexpected key {render(key)}`, 2)
        end
    end
end

return Assert
