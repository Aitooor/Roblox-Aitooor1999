--!strict
-- Headless parity tests pinning Lumen 0.8.4 point, budget, raise and XP curve numbers.
-- Run headless: luau tests/capabilities/AttributesPoints.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Points = require("../../src/framework/capabilities/Attributes/shared/Points")

-- R.cost(value)
Assert.equal(Points.cost(1), 1, "cost(1) == 1")
Assert.equal(Points.cost(9), 1, "cost(9) == 1")
Assert.equal(Points.cost(10), 2, "cost(10) == 2")
Assert.equal(Points.cost(99), 10, "cost(99) == 10")

-- R.budget(level)
Assert.equal(Points.budget(1), 0, "budget(1) == 0")
Assert.equal(Points.budget(2), 4, "budget(2) == 4")
Assert.equal(Points.budget(10), 41, "budget(10) == 41")
Assert.equal(Points.budget(25), 137, "budget(25) == 137")
Assert.equal(Points.budget(50), 368, "budget(50) == 368")

-- R.raise(s, i, steps)
local gained1, spent1 = Points.raise(1, 5, 10)
Assert.equal(gained1, 5, "raise(1, 5, 10) gains 5")
Assert.equal(spent1, 5, "raise(1, 5, 10) spends 5")

local gained2, spent2 = Points.raise(9, 4, 3)
Assert.equal(gained2, 2, "raise(9, 4, 3) gains 2 (9->10 costs 1, 10->11 costs 2)")
Assert.equal(spent2, 3, "raise(9, 4, 3) spends 3")

local gained3, spent3 = Points.raise(98, 100, 5)
Assert.equal(gained3, 1, "raise(98, 100, 5) stops at cap 99")
Assert.equal(spent3, 10, "raise(98, 100, 5) spends 10")

-- R.need(s)
local base1, job1 = Points.need(1, 1, true)
Assert.equal(base1, 38, "novice lv1 base need == 38")
Assert.equal(job1, 18, "novice lv1 job need == 18")

local base10, job5 = Points.need(10, 5, false)
Assert.equal(base10, 207, "lv10 base need == 207")
Assert.equal(job5, 437, "job5 class need == 437")

local base20, job10 = Points.need(20, 10, false)
Assert.equal(base20, 1623, "lv20 base need == 1623")
Assert.equal(job10, 2439, "job10 class need == 2439")

print("Attributes/Points tests passed")
