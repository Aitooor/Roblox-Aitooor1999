--!strict
local Daily = {}
function Daily.status(p: any, now: number)
    local day = math.floor(now / 86400)
    local ready = day > p.dailyDay
    local index = p.dailyIndex
    if ready then
        index = if day == p.dailyDay + 1 then index % 7 + 1 else 1
    end
    return { day = day, index = index, ready = ready }
end
function Daily.claim(p: any, now: number): boolean
    local s = Daily.status(p, now)
    if not s.ready then
        return false
    end
    p.dailyDay, p.dailyIndex = s.day, s.index
    if s.index == 7 then
        p.eggs.secret_glitch_egg = (p.eggs.secret_glitch_egg or 0) + 1
    else
        p.freeSpins += s.index
    end
    return true
end
return Daily
