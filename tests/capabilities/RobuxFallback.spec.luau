--!strict
local Pricing = require("../../src/framework/capabilities/RobuxFallback/shared/Pricing")

assert(Pricing.missingCoins(100, 250) == 150, "missing 150")
assert(Pricing.missingCoins(300, 250) == 0, "missing 0")
assert(Pricing.shouldOffer(100, 250) == true, "offer when short")
assert(Pricing.shouldOffer(250, 250) == false, "no offer when enough")
assert(Pricing.suggestRobux(0) == 0, "free item -> 0")
assert(Pricing.suggestRobux(900) == 141, "default rate 8 * 1.25")
assert(Pricing.suggestRobux(50) == 19, "minimum floor 19")

print("RobuxFallback.spec.luau ok")
