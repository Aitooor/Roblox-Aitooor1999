--!strict
-- Run headless: luau tests/capabilities/LobbyQueue.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Queue = require("../../src/framework/capabilities/Lobby/shared/Queue")

local defaults = Queue.resolve(nil)
Assert.equal(defaults.MinPlayers, 2, "default MinPlayers is 2")
Assert.equal(defaults.MaxPlayers, 12, "default MaxPlayers is 12")
Assert.equal(defaults.CountdownSeconds, 5, "default CountdownSeconds is 5")
Assert.equal(defaults.RequireAllReady, false, "default RequireAllReady is false")

local custom = Queue.resolve({
    Lobby = {
        MinPlayers = 3,
        MaxPlayers = 4,
        CountdownSeconds = 10,
        RequireAllReady = true,
    },
})
Assert.equal(custom.MinPlayers, 3, "custom MinPlayers applied")
Assert.equal(custom.MaxPlayers, 4, "custom MaxPlayers applied")
Assert.equal(custom.CountdownSeconds, 10, "custom CountdownSeconds applied")
Assert.equal(custom.RequireAllReady, true, "custom RequireAllReady applied")

local state = Queue.new()
Assert.isTrue(Queue.addPlayer(state, 101, 2), "add first player succeeds")
Assert.isTrue(not Queue.addPlayer(state, 101, 2), "duplicate player rejected")
Assert.isTrue(Queue.addPlayer(state, 102, 2), "add second player succeeds")
Assert.isTrue(not Queue.addPlayer(state, 103, 2), "third player rejected at maxPlayers=2")

local total, ready = Queue.counts(state)
Assert.equal(total, 2, "2 players in queue")
Assert.equal(ready, 0, "0 players ready initially")
Assert.isTrue(not Queue.canStart(state, defaults), "cannot start with 0 ready")

Assert.isTrue(Queue.setReady(state, 101, true), "setReady for 101 succeeds")
Assert.isTrue(not Queue.setReady(state, 999, true), "setReady for missing player fails")
Assert.isTrue(not Queue.canStart(state, defaults), "cannot start with 1/2 ready when MinPlayers=2")

Assert.isTrue(Queue.setReady(state, 102, true), "setReady for 102 succeeds")
Assert.isTrue(Queue.canStart(state, defaults), "can start with 2/2 ready")

-- RequireAllReady check with 3rd player unready
Queue.addPlayer(state, 103, 12)
Assert.isTrue(Queue.canStart(state, defaults), "can start when RequireAllReady=false and ready >= MinPlayers")
Assert.isTrue(
    not Queue.canStart(state, { MinPlayers = 2, MaxPlayers = 12, CountdownSeconds = 5, RequireAllReady = true }),
    "cannot start when RequireAllReady=true and 103 is not ready"
)

Assert.isTrue(Queue.removePlayer(state, 103), "removePlayer 103 succeeds")
Assert.isTrue(not Queue.removePlayer(state, 103), "removing missing player fails")
Assert.isTrue(
    Queue.canStart(state, { MinPlayers = 2, MaxPlayers = 12, CountdownSeconds = 5, RequireAllReady = true }),
    "can start when remaining players are all ready"
)

print("Lobby/Queue tests passed")
