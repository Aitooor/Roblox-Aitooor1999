--!strict
local Patterns = {}

-- Server time is shared with clients for readable, predictable windows.
function Patterns.window(now: number, epoch: number, crystal: boolean): (string, number, number)
    local elapsed = math.max(0, now - epoch)
    local cycle = math.floor(elapsed / 8)
    local phase = elapsed % 8
    if crystal then
        return if phase < 5 then "open" else "covered", if phase < 5 then 5 - phase else 8 - phase, cycle
    end
    return if phase >= 5 and phase < 7 then "precision" else "normal",
        if phase < 5 then 5 - phase elseif phase < 7 then 7 - phase else 8 - phase,
        cycle
end

function Patterns.bossPhase(hp: number, maxHp: number): number
    local ratio = hp / math.max(1, maxHp)
    return if ratio <= 0.33 then 3 elseif ratio <= 0.66 then 2 else 1
end

function Patterns.pulse(now: number, epoch: number, phase: number): (number, boolean, boolean, number)
    local elapsed = math.max(0, now - epoch)
    local cycle = math.floor(elapsed / 8)
    local t = elapsed % 8
    local outer = (cycle + phase) % 2 == 0
    return cycle, t >= 2 and t < 5, outer, math.max(0, 5 - t)
end

return Patterns
