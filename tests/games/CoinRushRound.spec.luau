--!strict
-- Run headless: luau tests/games/CoinRushRound.spec.luau
-- The game's rule is tested with fake capabilities, so "a round ends and the arena starts
-- over" is a fact and not a hope.

local Assert = require("../../src/test/testkit/Assert")
local Signal = require("../../src/framework/core/Signal")
local Round = require("../../src/games/coin-rush/server/Round")

local player = { Name = "Tester" }
local roster: { any } = { player }
local function players(): { any }
    return roster
end

local counters: { [string]: number } = {}
local started: { number } = {}
local resets = 0

local collected = Signal.new()
local expired = Signal.new()
local loaded = Signal.new()

local apis = {
    Timers = {
        expired = expired,
        start = function(seconds: number)
            table.insert(started, seconds)
        end,
    },
    Collectables = {
        collected = collected,
        reset = function()
            resets += 1
        end,
    },
    Progress = {
        get = function(_: any, counter: string): number
            return counters[counter] or 0
        end,
        add = function(_: any, counter: string, value: number): number
            counters[counter] = (counters[counter] or 0) + value
            return counters[counter]
        end,
        set = function(_: any, counter: string, value: number): number
            counters[counter] = value
            return value
        end,
    },
    Persistence = { loaded = loaded },
}

local info = Round.start(apis, players)
Assert.equal(info.counter, "rush_score", "the round score is the counter the board ranks")
Assert.equal(info.best, "rush_best", "and the best is its own counter")
Assert.equal(#started, 1, "the round clock starts")
Assert.equal(started[1], 60, "for a minute")

-- A pickup scores for the round in progress.
collected:fire(player, 7)
collected:fire(player, 3)
Assert.equal(counters.rush_score, 10, "pickups add to this round's score")
Assert.equal(counters.rush_best, nil, "and the best is not touched until the round ends")

-- The round ends: the best is recorded, the arena starts over, and the next round runs.
expired:fire()
Assert.equal(counters.rush_best, 10, "the round's score becomes the best")
Assert.equal(resets, 1, "the arena starts over")
Assert.equal(counters.rush_score, 0, "and the round score starts again")
Assert.equal(#started, 2, "with a new clock")

-- A weaker round must not lower the best.
collected:fire(player, 4)
expired:fire()
Assert.equal(counters.rush_best, 10, "a weaker round does not lower the best")
Assert.equal(resets, 2, "and the arena still restarts")

-- A player who joins mid-round starts that round at zero.
counters.rush_score = 99
loaded:fire(player)
Assert.equal(counters.rush_score, 0, "a late joiner starts the round at zero")

print("CoinRush/Round tests passed")
