--!strict
-- Run headless: luau tests/core/Logger.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Logger = require("../../src/framework/core/Logger")

local recorded: { { level: string, message: string } } = {}

local logger = Logger.new("Demo", function(level: string, message: string)
    table.insert(recorded, { level = level, message = message })
end)

logger:info("hello")
logger:warn("careful")
logger:error("boom")

Assert.equal(#recorded, 3, "three entries recorded")
Assert.equal(recorded[1].level, "INFO", "info level")
Assert.equal(recorded[1].message, "Demo: hello", "info prefixes the logger name")
Assert.equal(recorded[2].level, "WARN", "warn level")
Assert.equal(recorded[3].level, "ERROR", "error level")

print("core/Logger tests passed")
