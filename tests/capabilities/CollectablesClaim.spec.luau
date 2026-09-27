--!strict
-- Run headless: luau tests/capabilities/CollectablesClaim.spec.luau
-- The pickup rule is what stops a faked prompt from becoming free coins, so it is
-- pure and it is the thing under test.

local Assert = require("../../src/test/testkit/Assert")
local Claim = require("../../src/framework/capabilities/Collectables/shared/Claim")

local at = { X = 10, Y = 3.5, Z = -20 }
local live = { active = true, X = at.X, Y = at.Y, Z = at.Z }
local dead = { active = false, X = at.X, Y = at.Y, Z = at.Z }

Assert.isTrue(Claim.canTake(live, at, 20), "a live collectable within reach can be taken")
Assert.isTrue(not Claim.canTake(dead, at, 20), "a dead collectable cannot be taken again")
Assert.isTrue(not Claim.canTake(live, { X = 10, Y = 3.5, Z = 5 }, 20), "a player far away cannot take it")
Assert.isTrue(Claim.canTake(live, { X = 30, Y = 3.5, Z = -20 }, 20), "exactly at reach is allowed")
Assert.isTrue(not Claim.canTake(live, { X = 30.01, Y = 3.5, Z = -20 }, 20), "just past reach is not")
Assert.isTrue(not Claim.canTake(live, { X = at.X, Y = 100, Z = at.Z }, 20), "height counts too")

local function rejects(state: any, position: any, reach: any): boolean
    local ok = pcall(function()
        Claim.canTake(state, position, reach)
    end)
    return not ok
end

Assert.isTrue(rejects({ X = 0, Y = 0, Z = 0 }, at, 20), "a state without `active` is rejected")
Assert.isTrue(rejects(live, at, 0), "a zero reach is rejected")
Assert.isTrue(rejects(live, at, -5), "a negative reach is rejected")

print("Collectables/Claim tests passed")
