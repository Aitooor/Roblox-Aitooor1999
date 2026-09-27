--!strict
-- Run headless: luau tests/core/Config.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Config = require("../../src/framework/core/Config")

local defaults = { speed = 16, magnet = 0, name = "default" }

local resolved = Config.resolve(defaults, { speed = 24 })
Assert.equal(resolved.speed, 24, "override wins")
Assert.equal(resolved.magnet, 0, "missing override keeps the default")
Assert.equal(resolved.name, "default", "string default kept")

local untouched = Config.resolve(defaults)
Assert.equal(untouched.speed, 16, "no overrides keeps the default")

-- The result is a copy: mutating it must not change the input.
resolved.speed = 1
Assert.equal(defaults.speed, 16, "defaults are not mutated")

print("core/Config tests passed")
