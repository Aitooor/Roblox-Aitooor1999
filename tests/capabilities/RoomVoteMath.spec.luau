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

local players = { a = true, b = true, c = true }
local votes = { a = true, b = false, departed = true }
Assert.equal(VoteMath.replayGroup(players, votes, false), nil, "wait for missing vote")
local expired = assert(VoteMath.replayGroup(players, votes, true))
Assert.equal(#expired, 1, "ignore departed, declined and unanswered")
Assert.equal(expired[1], "a", "only willing active players replay")
local mixed = assert(VoteMath.replayGroup(players, { a = false, b = true, c = true }, false))
Assert.equal(#mixed, 2, "resolve before timeout when all reply")
Assert.equal(#assert(VoteMath.replayGroup(players, { a = false, b = false, c = false }, false)), 0, "all leave")

print("RoomVoteMath OK")
