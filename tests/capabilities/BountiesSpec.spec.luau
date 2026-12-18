--!strict
-- Run headless: luau tests/capabilities/BountiesSpec.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Board = require("../../src/framework/capabilities/Bounties/shared/Board")

local cfg = Board.normalise(nil)
Assert.equal(cfg.BaseBounty, 50, "default base")
Assert.equal(cfg.PerKillStep, 25, "default step")
Assert.equal(cfg.MaxBounty, 2500, "default max")
Assert.equal(cfg.ClaimShare, 1, "default share")

-- escalation
local state = Board.createState()
local r1 = Board.recordKill(state, cfg, "a", "Ann", "b")
Assert.equal(r1.NewBounty, 75, "first kill base+step")
Assert.equal(r1.ClaimedCoins, 0, "unwanted victim pays nothing")
local r2 = Board.recordKill(state, cfg, "a", "Ann", "b")
Assert.equal(r2.NewBounty, 100, "second kill escalates")
Assert.equal(Board.bountyOf(state, "a"), 100, "bountyOf")

-- clamp
local small = Board.normalise({ Bounties = { MaxBounty = 120 } })
local s2 = Board.createState()
for _ = 1, 10 do
    Board.recordKill(s2, small, "a", "Ann", "b")
end
Assert.equal(Board.bountyOf(s2, "a"), 120, "max clamp")

-- claim and reset
local r3 = Board.recordKill(state, cfg, "b", "Bob", "a")
Assert.equal(r3.ClaimedCoins, 100, "claims victim bounty")
Assert.equal(Board.bountyOf(state, "a"), 0, "victim reset")
Assert.equal(r3.NewBounty, 75, "killer escalates")
local half = Board.normalise({ Bounties = { ClaimShare = 0.5 } })
local s3 = Board.createState()
Board.recordKill(s3, half, "a", "Ann", "b")
Assert.equal(Board.recordKill(s3, half, "b", "Bob", "a").ClaimedCoins, 37, "share floors")

-- sorting
local s4 = Board.createState()
Board.recordKill(s4, cfg, "x", "X", "z")
Board.recordKill(s4, cfg, "y", "Y", "z")
Board.recordKill(s4, cfg, "y", "Y", "z")
local top = Board.topWanted(s4)
Assert.equal(top[1].PlayerId, "y", "highest first")
Assert.equal(top[2].PlayerId, "x", "second")
Assert.equal(#Board.topWanted(s4, 1), 1, "limit")
print("BountiesSpec ok")
