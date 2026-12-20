--!strict
-- Run headless: luau tests/capabilities/SurvivalGames.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Ranking = require("../../src/framework/capabilities/SurvivalGames/shared/Ranking")
local Session = require("../../src/framework/capabilities/SurvivalGames/shared/Session")

local state = Session.new({ "rps", "dice", "riddle" }, 2, {
    { userId = 1, name = "Aldo" },
    { userId = 2, name = "Aitor" },
})

Assert.equal(#Session.remainingGames(state), 3, "three games available initially")
Assert.equal(Session.pickGame(state, "unknown"), false, "rejects unknown game")
Assert.equal(Session.pickGame(state, "rps"), true, "picks first game")
Assert.equal(Session.pickGame(state, "rps"), false, "rejects repeated game")
Assert.equal(#Session.remainingGames(state), 2, "two games remain after pick")

Assert.equal(Session.recordOutcome(state, 1, true, 120), true, "Aldo survives round 1")
Assert.equal(Session.recordOutcome(state, 2, false, 80), true, "Aitor eliminated round 1")

local finish = Ranking.checkFinish(state)
Assert.equal(finish.finished, true, "match finishes with last player standing")
Assert.equal(finish.reason, "last_standing", "reason is last_standing")
Assert.equal(finish.winnerIds[1], 1, "Aldo is the winner")

local board = Ranking.build(state)
Assert.equal(board[1].rank, 1, "rank 1 assigned")
Assert.equal(board[1].name, "Aldo", "Aldo ranks first")
Assert.equal(board[2].rank, 2, "rank 2 assigned")
Assert.equal(board[2].alive, false, "Aitor marked eliminated")

-- Solo player must survive targetRounds
local solo = Session.new({ "a", "b", "c" }, 2, { { userId = 9, name = "Solo" } })
Assert.equal(Session.pickGame(solo, "a"), true, "solo round 1")
Session.recordOutcome(solo, 9, true, 100)
Assert.equal(Ranking.checkFinish(solo).finished, false, "solo continues until targetRounds")
Assert.equal(Session.pickGame(solo, "b"), true, "solo round 2")
Session.recordOutcome(solo, 9, true, 100)
Assert.equal(Ranking.checkFinish(solo).finished, true, "solo wins after targetRounds")
Assert.equal(Ranking.checkFinish(solo).reason, "survived_all", "reason is survived_all")

print("SurvivalGames OK")
