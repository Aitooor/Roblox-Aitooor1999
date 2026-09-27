--!strict
-- Run headless: luau tests/capabilities/LeaderboardBoard.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Board = require("../../src/framework/capabilities/Leaderboard/shared/Board")

local entries = {
    { UserId = "a", Score = 100 },
    { UserId = "b", Score = 250 },
    { UserId = "c", Score = 100 },
    { UserId = "d", Score = 10 },
}

-- The board is ordered by score, and ties break on the id so it never shuffles.
local top = Board.top(entries, 3)
Assert.equal(#top, 3, "the limit is respected")
Assert.equal(top[1].UserId, "b", "the highest score is first")
Assert.equal(top[2].UserId, "a", "a tie breaks on the id")
Assert.equal(top[3].UserId, "c", "and stays stable")
Assert.equal(Board.top(entries, 99)[4].UserId, "d", "a limit above the board size keeps everyone")

-- A place is competition-style, and the list agrees with place(): ties share one.
Assert.equal(top[1].Place, 1, "the highest score is first")
Assert.equal(top[2].Place, 2, "a tie shares the place of the better score")
Assert.equal(top[3].Place, 2, "both tied players are second, even if the list orders them")
Assert.equal(Board.top(entries, 99)[4].Place, 4, "the fourth entry is fourth")
Assert.equal(Board.place(entries, 100), 2, "place agrees with the list")
Assert.equal(Board.place(entries, 100), top[2].Place, "the two views never disagree")

-- The place rule itself.
Assert.equal(Board.place(entries, 1000), 1, "the top place")
Assert.equal(Board.place(entries, 5), 5, "below everyone")
Assert.equal(Board.place({}, 7), 1, "an empty board has one place, and it is the first")

-- A page can only answer inside itself: beyond it, there is no place to give.
Assert.equal(Board.place(entries, 5, 4), nil, "a place past the limit is unknown")
Assert.equal(Board.place(entries, 250, 4), 1, "a place inside the limit is given")
Assert.equal(Board.place(entries, 100, 4), 2, "and so is a shared one")

-- Nothing to order is no error, and the input is not mutated.
Assert.equal(#Board.top({}, 10), 0, "an empty board is empty")
Assert.equal(entries[1].UserId, "a", "the input order is untouched")
Assert.equal(entries[4].UserId, "d", "and neither is its tail")

local function rejects(value: any, limit: any): boolean
    local ok = pcall(function()
        Board.top(value, limit)
    end)
    return not ok
end

Assert.isTrue(rejects("nope", 10), "a non-list board is refused")
Assert.isTrue(rejects(entries, 0), "a zero limit is refused")
Assert.isTrue(
    rejects({ { UserId = "a", Score = 1 }, { UserId = "a", Score = 2 } }, 10),
    "a duplicate player is refused"
)
Assert.isTrue(rejects({ { UserId = "a", Score = 0 / 0 } }, 10), "a nan score is refused")

print("Leaderboard/Board tests passed")
