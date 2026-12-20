local G = require("../../src/games/escapa-pueblo-test/server/Modules/Ciudad/Grid")
for i = 1, 36 do
    local x, z = G.xy(i)
    assert(G.node(x, z) == i)
    local blocked = { [1] = true, [6] = true, [31] = true, [36] = true }
    local route, dist = G.routes(i, blocked)
    for j = 1, 36 do
        if blocked[j] and j ~= i then
            assert(not route[j])
        elseif i ~= j then
            assert(not blocked[route[j]] and dist[route[j]] == 1)
        end
    end
end
assert(G.result(1, 1, 3, 15, 99) == nil)
assert(G.result(4, 1, 3, 0, 9) == "ÚLTIMO EN PIE")
assert(G.result(3, 0, 4, 15, 20) == "APAGÓN TOTAL")
assert(G.result(3, 2, 4, 14, 20) == nil)
assert(G.result(3, 2, 4, 15, 20) == "CONTENCIÓN • ESCAPE EN GRUPO")
assert(G.result(1, 1, 2, 0, 0) == "CIUDAD PERDIDA")
assert(G.result(3, 2, 0, 0, -15) == nil)
assert(G.result(3, 1, 0, 0, -16) == "ÚLTIMO EN PIE")
assert(G.result(2, 2, 4, 15, 60, false) == nil)
assert(G.result(2, 2, 4, 15, 60, true) == "ESCAPE 10/10 • CONTENCIÓN")
assert(G.phase(2, 0, 120) == 1)
assert(G.phase(4, 5, 120) == 2)
assert(G.phase(4, 15, 90) == 3)
assert(G.phase(4, 15, 0) == 4)
assert(G.vigiaSpeed(1, 10, 0) < G.vigiaSpeed(2, 10, 0))
assert(G.vigiaSpeed(2, 10, 0) < G.vigiaSpeed(3, 10, 0))
assert(G.vigiaSpeed(3, 10, 0) < G.vigiaSpeed(4, 10, 0))
assert(G.vigiaSpeed(3, 10, 3) > G.vigiaSpeed(3, 10, 0))
assert(G.levelConfig(1).name == "Fácil" and G.levelConfig(2).name == "Normal" and G.levelConfig(3).name == "Difícil")
assert(G.levelConfig(99).name == "Normal")
assert(G.vigiaSpeed(2, 10, 0, 1) < G.vigiaSpeed(2, 10, 0, 2))
assert(G.vigiaSpeed(2, 10, 0, 2) < G.vigiaSpeed(2, 10, 0, 3))
assert(G.rank(3000, 3, true) == "S+")
assert(G.rank(2100, 3, true) == "S")
assert(G.rank(1300, 3, true) == "A")
assert(G.rank(500, 3, true) == "B")
assert(G.rank(2500, 3, false) == "B")
assert(G.rank(1500, 2, false) == "C")
assert(G.rank(400, 1, false) == "D")
assert(G.charge(13, 4, 1, 2, 0.5) == 12)
assert(G.charge(13, 3, 2, 2, 0.5) == 0)
assert(G.charge(13, 4, 2, 2, 0.5) == 13.5)
for t = 0, 47 do
    local on, warnCut = G.shelter(1, t)
    assert(on ~= G.shelter(2, t))
    assert(on == G.shelter(3, t))
    assert(warnCut == (t % 24 >= 9 and t % 24 < 12))
end
print("City routing, shelter cycles and win conditions OK")

local Chance = require("../../src/framework/capabilities/ReceiptLedger/shared/SecondChance")
local now = 3
local function clock()
    return now
end
local calls = 0
local function revive()
    calls += 1
    return true
end
Chance.open("user", "first", 10, revive)
assert(not Chance.reserve("user", "wrong", clock))
local stale = Chance.reserve("user", "first", clock)
assert(not stale(false))
Chance.open("user", "second", 9, revive)
assert(not stale(true))
local valid = Chance.reserve("user", "second", clock)
assert(valid(true) and not valid(true))
Chance.open("user", "third", 9, revive)
local late = Chance.reserve("user", "third", clock)
now = 9
assert(not late(true) and calls == 1)
Chance.cancel("user")
print("Continuation success, replay, stale and late requests OK")
