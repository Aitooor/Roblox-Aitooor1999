--!strict
-- Run headless: luau tests/capabilities/RoomVoteMath.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local VoteMath = require("../../src/framework/capabilities/RoomVote/shared/VoteMath")

Assert.equal(VoteMath.insideZone({ X = 3, Y = 1, Z = 4 }, { X = 0, Y = 0, Z = 0 }, 10.5, 7), true, "inside porch")
Assert.equal(VoteMath.insideZone({ X = 12, Y = 0, Z = 0 }, { X = 0, Y = 0, Z = 0 }, 10.5, 7), false, "outside radius")
Assert.equal(VoteMath.insideZone({ X = 0, Y = 8, Z = 0 }, { X = 0, Y = 0, Z = 0 }, 10.5, 7), false, "too high")

Assert.equal(VoteMath.tally({ 0, 0, 0 }, 2), 2, "defaults to normal on no votes")
Assert.equal(VoteMath.tally({ 1, 2, 1 }, 2), 2, "picks highest count")
Assert.equal(VoteMath.tally({ 0, 0, 3 }, 2), 3, "hard wins")
Assert.equal(VoteMath.validChoice(2, 3), true, "integer in range valid")
Assert.equal(VoteMath.validChoice(2.5, 3), false, "fraction rejected")
Assert.equal(VoteMath.validChoice(4, 3), false, "out of range rejected")

print("RoomVoteMath OK")
