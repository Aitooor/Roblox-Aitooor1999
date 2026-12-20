--!strict
-- Run headless: luau tests/capabilities/MatchPhasesMath.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local PhaseMath = require("../../src/framework/capabilities/MatchPhases/shared/PhaseMath")

local state = PhaseMath.new("Lobby")
Assert.equal(state.phase, "Lobby", "initial phase set")
Assert.equal(state.deadline, 0, "no deadline initially")
Assert.equal(state.round, 0, "round starts at zero")
Assert.equal(PhaseMath.isExpired(state, 100), false, "untimed phase never expires")

state = PhaseMath.nextRound(state)
Assert.equal(state.round, 1, "round increments")

state = PhaseMath.transition(state, "Active", 100, 60)
Assert.equal(state.phase, "Active", "phase transitions")
Assert.equal(state.deadline, 160, "deadline computed from now + duration")
Assert.equal(state.round, 1, "round preserved across transition")
Assert.equal(PhaseMath.isExpired(state, 159.9), false, "not expired before deadline")
Assert.equal(PhaseMath.isExpired(state, 160), true, "expired at deadline")

state = PhaseMath.transition(state, "Lobby", 170)
Assert.equal(state.deadline, 0, "untimed transition clears deadline")
Assert.equal(PhaseMath.isExpired(state, 999), false, "cleared deadline never expires")

print("MatchPhasesMath OK")
