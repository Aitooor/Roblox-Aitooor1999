--!strict
local Journey = {}

function Journey.target(level: number): string
    if level == 0 then
        return "nest"
    end
    if level == 1 then
        return "crystal"
    end
    return ({ "boss", "nest", "crystal" })[(level - 2) % 3 + 1]
end

function Journey.record(p: any, event: string)
    if Journey.target(p.rebirths) == event then
        p.challengeDone = true
    end
end

function Journey.ascend(p: any, expected: number, price: number): boolean
    if expected ~= p.rebirths or not p.challengeDone or p.coins < price then
        return false
    end
    p.rebirths += 1
    p.coins = 75
    p.challengeDone = false
    p.eggs.crystal_egg = (p.eggs.crystal_egg or 0) + 1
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
