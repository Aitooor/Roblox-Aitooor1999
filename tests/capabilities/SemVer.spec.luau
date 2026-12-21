--!strict
local SemVer = require("../../src/framework/capabilities/SemVer/shared/SemVer")

local spec = { Major = 0, Minor = 10, Patch = 0, Prerelease = "dev" }
assert(SemVer.base(spec) == "0.10.0", "base mismatch")
assert(SemVer.label(spec) == "0.10.0-dev", "label mismatch")
assert(SemVer.full(spec, 144) == "0.10.0-dev+p144", "full mismatch")
assert(SemVer.full(spec, nil) == "0.10.0-dev", "full nil mismatch")
assert(SemVer.isValid("1.2.3") == true, "valid release")
assert(SemVer.isValid("0.10.0-dev+p144") == true, "valid prerelease+build")
assert(SemVer.isValid("01.2.3") == false, "leading zero invalid")
assert(SemVer.isValid("v144") == false, "raw place version invalid")

print("SemVer.spec.luau ok")
