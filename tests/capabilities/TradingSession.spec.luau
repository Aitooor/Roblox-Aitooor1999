--!strict
-- Run headless: luau tests/capabilities/TradingSession.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Session = require("../../src/framework/capabilities/Trading/shared/Session")

-- Creating a session starts open with zero offers and unconfirmed sides.
local s = Session.create("alice", "bob", "t1")
Assert.equal(s.Id, "t1", "session preserves Id")
Assert.equal(s.Status, "open", "new session is open")
Assert.equal(s.OfferA, 0, "offer A starts at 0")
Assert.equal(s.OfferB, 0, "offer B starts at 0")
Assert.isTrue(not s.ConfirmedA and not s.ConfirmedB, "neither player starts confirmed")

-- Setting offers and confirming: changing an offer resets both confirmations.
local okA, errA = Session.setOffer(s, "alice", 50)
Assert.isTrue(okA and errA == nil, "alice sets offer to 50")
local okConfirmA = Session.confirm(s, "alice")
Assert.isTrue(okConfirmA, "alice confirms")
Assert.isTrue(s.ConfirmedA, "ConfirmedA is true")

local okB = Session.setOffer(s, "bob", 20)
Assert.isTrue(okB, "bob sets offer to 20")
Assert.isTrue(not s.ConfirmedA and not s.ConfirmedB, "changing offer resets both confirmations")

-- Cannot execute until both confirm.
local canBefore, reasonBefore = Session.canExecute(s, 100, 100)
Assert.isTrue(not canBefore, "cannot execute before both confirm")
Assert.equal(reasonBefore, "both players must confirm", "reason explains missing confirmation")

Session.confirm(s, "alice")
Session.confirm(s, "bob")

-- Insufficient balance blocks execution without closing the session.
local failExec = Session.execute(s, 40, 100)
Assert.isTrue(not failExec.Ok, "insufficient balance fails execution")
Assert.equal(s.Status, "open", "failed execution keeps session open")

-- Valid execution computes net deltas and closes session.
local okExec = Session.execute(s, 100, 50)
Assert.isTrue(okExec.Ok, "valid execution succeeds")
Assert.equal(okExec.DeltaA, -30, "alice pays 50 and receives 20 -> -30")
Assert.equal(okExec.DeltaB, 30, "bob pays 20 and receives 50 -> +30")
Assert.equal(s.Status, "executed", "executed session is marked executed")

-- Closed session rejects further mutations.
local postOffer, postReason = Session.setOffer(s, "alice", 10)
Assert.isTrue(not postOffer, "cannot setOffer after execution")
Assert.equal(postReason, "trade is closed", "reason explains closed trade")

-- Cancellation closes an open session and blocks execution.
local s2 = Session.create("alice", "bob")
Session.setOffer(s2, "alice", 10)
Session.confirm(s2, "alice")
local okCancel = Session.cancel(s2, "bob")
Assert.isTrue(okCancel, "bob can cancel open session")
Assert.equal(s2.Status, "cancelled", "session status becomes cancelled")
local canCancelled = Session.canExecute(s2, 100, 100)
Assert.isTrue(not canCancelled, "cancelled session cannot execute")

-- Validation rejects self-trade, non-participants, and negative/fractional offers.
local selfOk = pcall(function()
    Session.create("alice", "alice")
end)
Assert.isTrue(not selfOk, "cannot create self-trade")

local s3 = Session.create("alice", "bob")
local outsiderOk = Session.setOffer(s3, "charlie", 10)
Assert.isTrue(not outsiderOk, "outsider cannot setOffer")
local negOk = Session.setOffer(s3, "alice", -5)
Assert.isTrue(not negOk, "negative offer is rejected")
local fracOk = Session.setOffer(s3, "alice", 1.5)
Assert.isTrue(not fracOk, "fractional offer is rejected")

print("Trading/Session tests passed")
