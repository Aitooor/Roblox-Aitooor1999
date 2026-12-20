-- Street graph. The simulation only travels along edges, never through blocks.
local Grid = {}
function Grid.node(x, z)
    return 1 + x + 6 * z
end
function Grid.xy(i)
    return (i - 1) % 6, math.floor((i - 1) / 6)
end
function Grid.closed(closures, a, b)
    return closures and closures[math.min(a, b) * 64 + math.max(a, b)]
end
function Grid.routes(start, lit, closures)
    local queue = { start }
    local first = { [start] = start }
    local dist = { [start] = 0 }
    local head = 1
    while head <= #queue do
        local i = queue[head]
        head += 1
        local x, z = Grid.xy(i)
        for _, step in { { 1, 0 }, { 0, 1 }, { -1, 0 }, { 0, -1 } } do
            local a, b = x + step[1], z + step[2]
            local j = Grid.node(a, b)
            if
                a >= 0
                and a < 6
                and b >= 0
                and b < 6
                and not first[j]
                and not lit[j]
                and not Grid.closed(closures, i, j)
            then
                first[j] = if i == start then j else first[i]
                dist[j] = dist[i] + 1
                table.insert(queue, j)
            end
        end
    end
    return first, dist
end
-- Alternate diagonal pairs of street shelters, with a warning before each cut.
function Grid.shelter(index, elapsed)
    local phase = (elapsed + (if index % 2 == 0 then 12 else 0)) % 24
    return phase < 12, phase >= 9 and phase < 12
end
function Grid.charge(current, powered, present, alive, dt)
    if powered < 4 or alive == 0 then
        return 0
    end
    if present < alive then
        return math.max(0, current - dt * 2)
    end
    return current + dt
end
function Grid.phase(powered, held, left)
    if left <= 0 then
        return 4
    end
    if held >= 15 then
        return 3
    end
    if powered >= 4 then
        return 2
    end
    return 1
end
local LEVELS = {
    {
        name = "Fácil",
        roundTime = 240,
        speedMult = 0.86,
        shelterR = 14,
        stationR = 21,
        turboCd = 4.4,
        stun = 2.0,
        stunLate = 1.5,
        parryImm = 4.5,
        sealTime = 1.0,
        genBoost = 15,
    },
    {
        name = "Normal",
        roundTime = 210,
        speedMult = 1.0,
        shelterR = 12,
        stationR = 18,
        turboCd = 5.2,
        stun = 1.7,
        stunLate = 1.2,
        parryImm = 6.0,
        sealTime = 1.2,
        genBoost = 0,
    },
    {
        name = "Difícil",
        roundTime = 180,
        speedMult = 1.14,
        shelterR = 10,
        stationR = 15,
        turboCd = 6.0,
        stun = 1.4,
        stunLate = 0.9,
        parryImm = 7.5,
        sealTime = 1.5,
        genBoost = -10,
    },
}
function Grid.levelConfig(level)
    return LEVELS[if level == 1 or level == 3 then level else 2]
end
function Grid.vigiaSpeed(phase, elapsed, event, level)
    local burst = elapsed % 9 < 3
    local enraged = event == 3 or event == 6
    local base
    if phase == 4 then
        base = 37 + (if enraged then 3 else 0)
    elseif phase == 3 then
        base = 28 + (if burst then 5 else 0) + (if enraged then 3 else 0)
    elseif phase == 2 then
        base = 24.5 + (if burst then 5.5 else 0) + (if enraged then 3.5 else 0)
    else
        base = 21 + (if elapsed > 110 then 2.5 else 0) + (if burst then 6 else 0) + (if enraged then 3.5 else 0)
    end
    return base * Grid.levelConfig(level).speedMult
end
function Grid.rank(score, phase, escaped)
    if escaped then
        return if score >= 2800 then "S+" elseif score >= 2000 then "S" elseif score >= 1200 then "A" else "B"
    end
    return if phase >= 3 then "B" elseif score >= 1400 then "C" else "D"
end
function Grid.result(initial, alive, powered, held, left, escaped)
    if alive == 0 then
        return "APAGÓN TOTAL"
    end
    if escaped then
        return "ESCAPE 10/10 • CONTENCIÓN"
    end
    if powered == 4 and held >= 15 and escaped == nil then
        return "CONTENCIÓN • ESCAPE EN GRUPO"
    end
    if initial > 1 and alive == 1 then
        return "ÚLTIMO EN PIE"
    end
    if left <= 0 and initial == 1 then
        return "CIUDAD PERDIDA"
    end
    return nil
end
return Grid
