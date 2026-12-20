--!strict
-- Run headless: luau tests/capabilities/ReceiptLedgerReservation.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Reservation = require("../../src/framework/capabilities/ReceiptLedger/shared/Reservation")

local validKeys = { Revive = true, Shield = true }
local inv = Reservation.normalize(nil, validKeys, 100)
Assert.equal(inv.Revive, 0, "default count zero")

Assert.equal(Reservation.grantReceipt(inv, "rcpt-1", "Revive"), true, "first receipt grants")
Assert.equal(Reservation.grantReceipt(inv, "rcpt-1", "Revive"), false, "duplicate receipt ignored")
Assert.equal(inv.Revive, 1, "balance incremented once")

Assert.equal(Reservation.reserve(inv, "hold-1", "Revive", 100, 90), true, "reserve succeeds")
Assert.equal(inv.Revive, 0, "balance decremented on reserve")
Assert.equal(Reservation.reserve(inv, "hold-2", "Revive", 100, 90), false, "cannot reserve empty")

local recovered = Reservation.normalize(inv, validKeys, 200)
Assert.equal(recovered.Revive, 1, "expired hold refunded automatically")

Assert.equal(Reservation.reserve(recovered, "hold-3", "Revive", 200, 90), true, "re-reserve works")
Assert.equal(Reservation.confirm(recovered, "hold-3"), true, "confirm clears pending hold")
Assert.equal(recovered.Revive, 0, "confirmed item stays consumed")

print("ReceiptLedgerReservation OK")
