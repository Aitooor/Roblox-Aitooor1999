--!strict
-- Run headless: luau tests/games/BoardFormat.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local BoardFormat = require("../../src/games/grow-brainrot-egg/shared/BoardFormat")

Assert.equal(BoardFormat.number(0), "0", "formats zero")
Assert.equal(BoardFormat.number(42), "42", "formats small integer")
Assert.equal(BoardFormat.number(1500), "1.5K", "formats thousands")
Assert.equal(BoardFormat.number(101800), "101.8K", "formats hundred thousands")
Assert.equal(BoardFormat.number(2500000), "2.5M", "formats millions")

Assert.equal(BoardFormat.duration(0), "0s", "formats 0 seconds")
Assert.equal(BoardFormat.duration(45), "45s", "formats seconds")
Assert.equal(BoardFormat.duration(125), "2m 05s", "formats minutes and padded seconds")
Assert.equal(BoardFormat.duration(5040), "1h 24m", "formats hours and minutes")
Assert.equal(BoardFormat.duration(93600), "1d 2h", "formats days and hours")

print("BoardFormat tests passed")
