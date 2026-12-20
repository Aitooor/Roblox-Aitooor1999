local D = require("../../src/games/escapa-pueblo-test/server/Modules/Ciudad/District")
local G = require("../../src/games/escapa-pueblo-test/server/Modules/Ciudad/Grid")
local worst = 0
for level = 1, 3 do
    local cfg = G.levelConfig(level)
    for _, count in { 1, 2, 4 } do
        local prev = nil
        for i = 1, 1000 do
            local p = D.generate(i * 17301, prev, G)
            local seen = {}
            local same = 0
            for k, id in p.order do
                assert(not seen[id] and p.nodes[k] ~= p.shelters[k])
                seen[id] = true
                if prev then
                    assert(p.nodes[k] ~= prev.nodes[k] and p.gate ~= prev.gate)
                    if id == prev.order[k] then
                        same += 1
                    end
                end
            end
            assert(same <= 1)
            local _, dist = G.routes(p.gate, {}, p.closures)
            for n = 1, 36 do
                assert(dist[n], "unreachable junction")
            end
            for edge in p.closures do
                local a, b = math.floor(edge / 64), edge % 64
                assert(G.closed(p.closures, b, a))
                assert(not prev or not prev.closures[edge])
            end
            for _, v in p.nodes do
                assert(dist[v])
            end
            local elapsed = D.route(p, G) + 3 * cfg.sealTime + 3 * 2.2
            worst = math.max(worst, elapsed)
            assert(elapsed <= D.duration(1, cfg.genBoost))
            if level == 2 then
                assert(elapsed <= 65)
            end
            assert(elapsed / count + 3 * cfg.sealTime < D.duration(count, cfg.genBoost))
            prev = p
        end
    end
end
local deadline, crossed = D.cross(nil, 10, 0.01, 11)
assert(crossed and deadline == 25)
assert(D.cross(deadline, 18, 7, 10) == 25)
assert(not select(2, D.cross(25, 25, 0, 1)))
assert(not select(2, D.cross(nil, 10, 5, 11.1)))
assert(D.finish(20, 19, 1, 1) == nil)
assert(D.finish(20, 20, 1, 1) == "ESCAPE • CONTENCIÓN")
assert(D.finish(20, 10, 1, 0) == "ESCAPE • CONTENCIÓN")
assert(D.finish(20, 20, 0, 2) == "CIUDAD PERDIDA")
assert(D.canRescue(20, 18, { trapped = true }))
assert(not D.canRescue(20, 19, { trapped = true }))
assert(not D.canRescue(20, 15, { trapped = true, waiting = true }))
print("9000 district cases OK; worst solo estimate", worst)
