--!strict
-- Run headless: luau tests/games/Version.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Version = require("../../src/games/escapa-pueblo-test/shared/Version")

Assert.equal(Version.base(), "0.10.0", "base version should be 0.10.0")
Assert.equal(Version.label(), "0.10.0-dev", "label should include dev prerelease")
Assert.equal(Version.full(nil), "0.10.0-dev", "full with nil placeVersion omits metadata")
Assert.equal(Version.full(0), "0.10.0-dev", "full with 0 placeVersion omits metadata")
Assert.equal(Version.full(120), "0.10.0-dev+p120", "full appends +p<PlaceVersion>")

Assert.isTrue(Version.isValid(Version.base()), "base is valid SemVer")
Assert.isTrue(Version.isValid(Version.label()), "label is valid SemVer")
Assert.isTrue(Version.isValid(Version.full(120)), "full is valid SemVer")
Assert.isTrue(Version.isValid("1.0.0"), "1.0.0 is valid SemVer")
Assert.isTrue(Version.isValid("1.2.3-rc.1+p42"), "1.2.3-rc.1+p42 is valid SemVer")

Assert.isTrue(not Version.isValid("v119"), "v119 is not SemVer")
Assert.isTrue(not Version.isValid("119"), "119 is not SemVer")
Assert.isTrue(not Version.isValid("01.0.0"), "leading zero is not SemVer")
Assert.isTrue(not Version.isValid("1.2"), "missing patch is not SemVer")
