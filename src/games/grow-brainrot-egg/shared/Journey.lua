--!strict
local Journey = {}

function Journey.target(level: number): string
    if level == 0 then
        return "nest"
    end
    if level == 1 then
        return "crystal"
    end
    return ({ "boss", "smash", "hatch", "fusion", "crystal", "nest" })[(level - 2) % 6 + 1]
end

function Journey.goal(level: number): number
    return ({
        smash = 8,
        hatch = 3,
        fusion = 1,
        crystal = if level == 1 then 1 else 4,
        nest = if level == 0 then 1 else 2,
        boss = 1,
    })[Journey.target(level)] or 1
end

function Journey.record(p: any, event: string, amount: number?)
    if p.challengeDone then
        return
    end
    local target = Journey.target(p.rebirths)
    if target == "boss" and event == "crystal" then
        p.journeyAlt = (p.journeyAlt or 0) + (amount or 1)
        if p.journeyAlt >= 6 then
            p.challengeDone = true
        end
    elseif target == event then
        p.journeyProgress = (p.journeyProgress or 0) + (amount or 1)
        if p.journeyProgress >= Journey.goal(p.rebirths) then
            p.challengeDone = true
        end
    end
end

function Journey.ascend(p: any, expected: number, price: number): boolean
    if expected ~= p.rebirths or not p.challengeDone or p.coins < price then
        return false
    end
    p.rebirths += 1
    p.coins = 75
    p.challengeDone = false
    p.journeyProgress, p.journeyAlt = 0, 0
    p.eggs.crystal_egg = (p.eggs.crystal_egg or 0) + 1
    if p.rebirths % 5 == 0 then
        p.eggs.galaxy_egg = (p.eggs.galaxy_egg or 0) + 1
    end
    return true
end

function Journey.access(p: any, gate: any): boolean
    return p.rebirths >= gate.rebirth or p.unlockedZones["z" .. gate.id] == true
end

function Journey.unlock(p: any, gate: any): boolean
    if Journey.access(p, gate) then
        return true
    end
    if p.coins < gate.cost then
        return false
    end
    p.coins -= gate.cost
    p.unlockedZones["z" .. gate.id] = true
    return true
end

return Journey
