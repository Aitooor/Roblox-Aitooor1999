-- Deterministic quadrant templates. The outer loop and plaza approaches never close.
local D = {}
local corners = { 1, 6, 36, 31 }
local slots = { { 2, 7, 8 }, { 5, 12, 11 }, { 35, 30, 29 }, { 32, 25, 26 } }
local blocks = { { 1, 2, 7, 8 }, { 4, 5, 10, 11 }, { 22, 23, 28, 29 }, { 19, 20, 25, 26 } }
local function distance(a, b)
    return math.abs((a - 1) % 6 - (b - 1) % 6) + math.abs(math.floor((a - 1) / 6) - math.floor((b - 1) / 6))
end
-- Cache distances from the four generators, including the current roadworks.
function D.route(plan, grid)
    local distances = {}
    if grid then
        for i = 1, 4 do
            local _, dist = grid.routes(plan.nodes[i], {}, plan.closures)
            distances[plan.nodes[i]] = dist
        end
    end
    local function steps(a, b)
        if grid then
            return distances[a][b] or math.huge
        end
        return distance(a, b)
    end
    local best = math.huge
    for i = 1, 4 do
        for _, step in { -1, 1 } do
            local n = plan.nodes[i]
            local length = 0
            for j = 1, 3 do
                local k = plan.nodes[(i - 1 + j * step) % 4 + 1]
                length += steps(n, k)
                n = k
            end
            best = math.min(best, length + steps(n, ({ 15, 16, 22, 21 })[(i - 1 + 3 * step) % 4 + 1]))
        end
    end
    -- includes plaza approach and walking between seals
    return (best * 68 + 120) / 22
end
local function generate(seed, previous, fallback)
    local function pick(n)
        seed = seed * 48271 % 2147483647
        return math.floor(seed * n / 2147483647) + 1
    end
    local p = { seed = seed, order = { 1, 2, 3, 4 }, nodes = {}, shelters = {}, venues = {}, event = pick(3) }
    for i = 4, 2, -1 do
        local j = pick(i)
        p.order[i], p.order[j] = p.order[j], p.order[i]
    end
    if previous then
        local matches = 0
        for i, v in p.order do
            if previous.order[i] == v then
                matches += 1
            end
        end
        if matches > 1 then
            local shift = pick(3)
            for i = 1, 4 do
                p.order[i] = previous.order[(i - 1 + shift) % 4 + 1]
            end
        end
    end
    for i, opt in slots do
        local k = pick(3)
        if previous and previous.nodes[i] == opt[k] then
            k = k % 3 + 1
        end
        if fallback then
            k = if previous and previous.nodes[i] == opt[3] then 1 else 3
        end
        p.nodes[i] = opt[k]
        p.shelters[i] = opt[(k - 1 + pick(2)) % 3 + 1]
        local choices = {}
        for _, v in blocks[i] do
            local dx = (p.nodes[i] - 1) % 6 - (v - 1) % 6
            local dz = math.floor((p.nodes[i] - 1) / 6) - math.floor((v - 1) / 6)
            if dx >= 0 and dx <= 1 and dz >= 0 and dz <= 1 then
                table.insert(choices, v)
            end
        end
        local tile = choices[pick(#choices)]
        p.venues[tile] = { kind = p.order[i], index = i, turn = pick(4) - 1 }
    end
    -- Each work site closes one spoke, never the outer ring or a plaza entrance.
    p.closures = {}
    for _, node in { 8, 11, 29, 26 } do
        local k = pick(4)
        local delta = ({ -6, -1, 1, 6 })[k]
        local key = math.min(node, node + delta) * 64 + math.max(node, node + delta)
        if previous and previous.closures[key] then
            delta = ({ -6, -1, 1, 6 })[k % 4 + 1]
            key = math.min(node, node + delta) * 64 + math.max(node, node + delta)
        end
        p.closures[key] = true
    end
    p.nodes[5] = 15
    local gate = pick(4)
    if previous and previous.gate == corners[gate] then
        gate = gate % 4 + 1
    end
    p.gate = corners[gate]
    return p
end
function D.generate(seed, previous, grid)
    local best
    for _ = 1, 8 do
        local p = generate(seed, previous)
        local cost = D.route(p, grid)
        if cost + 10.2 <= 65 then
            return p
        end

        seed = (seed * 16807) % 2147483647
    end
    best = generate(seed, previous, true)
    best.closures = {}
    best.fallback = true
    return best
end
function D.duration(count, boost)
    return (if count <= 1 then 90 elseif count == 2 then 70 else 56) + boost
end
function D.cross(deadline, now, left, distanceToGate)
    if left <= 0 or (deadline and now >= deadline) or distanceToGate > 11 then
        return deadline, false
    end
    return deadline or now + 15, true
end
function D.finish(deadline, now, crossed, remaining)
    if deadline then
        if remaining == 0 or now >= deadline then
            return if crossed > 0 then "ESCAPE • CONTENCIÓN" else "CIUDAD PERDIDA"
        end
    end
    return nil
end
function D.canRescue(deadline, now, target)
    return deadline ~= nil
        and deadline - now >= 2
        and target ~= nil
        and target.trapped == true
        and not target.crossed
        and not target.waiting
end
return D
