--!strict
-- Run headless: luau tests/capabilities/MatchmakingRating.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Rating = require("../../src/framework/capabilities/Matchmaking/shared/Rating")

local function near(actual: number, expected: number, eps: number, label: string)
    if math.abs(actual - expected) > eps then
        error(`{label}: expected ~{expected}, got {actual}`, 2)
    end
end

-- expectedScore
near(Rating.expectedScore(1000, 1000), 0.5, 1e-6, "equal ratings expect 0.5")
Assert.isTrue(Rating.expectedScore(1400, 1000) > 0.9, "400pt advantage expects > 0.9")
near(Rating.expectedScore(1250, 950) + Rating.expectedScore(950, 1250), 1.0, 1e-9, "expected scores sum to 1")

-- updateElo: equal ratings win with default K=32
local winA, loseB = Rating.updateElo(1000, 1000, 1)
Assert.equal(winA, 1016, "equal win grants +16")
Assert.equal(loseB, 984, "equal loss subtracts 16")

-- updateElo: draw keeps equal ratings unchanged
local drawA, drawB = Rating.updateElo(1000, 1000, 0.5)
Assert.equal(drawA, 1000, "equal draw keeps A at 1000")
Assert.equal(drawB, 1000, "equal draw keeps B at 1000")

-- updateElo: upset grants more than expected win
local upsetWin, upsetLoss = Rating.updateElo(900, 1300, 1, 32)
Assert.isTrue(upsetWin - 900 > 25, "upset win grants > 25 Elo")
Assert.equal(upsetWin + upsetLoss, 2200, "total Elo is conserved")

-- balanceTeams: 2 teams
local twoTeams = Rating.balanceTeams({
    { Id = "p1", Rating = 1200 },
    { Id = "p2", Rating = 1100 },
    { Id = "p3", Rating = 1000 },
    { Id = "p4", Rating = 900 },
}, 2)
Assert.equal(#twoTeams, 2, "returns 2 teams")
Assert.equal(#twoTeams[1], 2, "team 1 has 2 players")
Assert.equal(#twoTeams[2], 2, "team 2 has 2 players")
Assert.equal(twoTeams[1][1].Rating + twoTeams[1][2].Rating, 2100, "team 1 total rating is 2100")
Assert.equal(twoTeams[2][1].Rating + twoTeams[2][2].Rating, 2100, "team 2 total rating is 2100")

-- balanceTeams: 3 teams with uneven count
local threeTeams = Rating.balanceTeams({
    { Id = "a", Rating = 1500 },
    { Id = "b", Rating = 1400 },
    { Id = "c", Rating = 1300 },
    { Id = "d", Rating = 1100 },
    { Id = "e", Rating = 1000 },
}, 3)
Assert.equal(#threeTeams, 3, "returns 3 teams")
local totalAssigned = #threeTeams[1] + #threeTeams[2] + #threeTeams[3]
Assert.equal(totalAssigned, 5, "all 5 players assigned across 3 teams")

-- balanceTeams: empty input
local emptyTeams = Rating.balanceTeams({}, 2)
Assert.equal(#emptyTeams, 2, "empty input still returns requested team count")
Assert.equal(#emptyTeams[1], 0, "team 1 is empty")
Assert.equal(#emptyTeams[2], 0, "team 2 is empty")

print("Matchmaking/Rating tests passed")
