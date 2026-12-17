--!strict
-- TowerDefense/Path: pure path waypoints, tower pads, tower catalog, and placement math.

export type Point = {
    x: number,
    y: number,
    z: number,
}

export type TowerDef = {
    Id: string,
    Name: string,
    Cost: number,
    Range: number,
    Damage: number,
    Rate: number,
}

local Path = {}

Path.Waypoints = {
    { x = -40, y = 2, z = -20 },
    { x = -15, y = 2, z = -20 },
    { x = -15, y = 2, z = 15 },
    { x = 15, y = 2, z = 15 },
    { x = 15, y = 2, z = -15 },
    { x = 40, y = 2, z = -15 },
} :: { Point }

Path.TowerPads = {
    { x = -28, y = 1, z = -10 },
    { x = -28, y = 1, z = 5 },
    { x = -5, y = 1, z = 0 },
    { x = 5, y = 1, z = 0 },
    { x = 28, y = 1, z = 5 },
    { x = 28, y = 1, z = -25 },
} :: { Point }

Path.Towers = {
    Blaster = {
        Id = "Blaster",
        Name = "Blaster",
        Cost = 25,
        Range = 24,
        Damage = 20,
        Rate = 1.2,
    },
    Sniper = {
        Id = "Sniper",
        Name = "Sniper",
        Cost = 60,
        Range = 48,
        Damage = 65,
        Rate = 0.5,
    },
    Frost = {
        Id = "Frost",
        Name = "Frost",
        Cost = 45,
        Range = 22,
        Damage = 12,
        Rate = 1.0,
    },
} :: { [string]: TowerDef }

Path.TowerOrder = { "Blaster", "Sniper", "Frost" } :: { string }

function Path.getTower(id: string): TowerDef?
    return Path.Towers[id]
end

function Path.distance(a: Point, b: Point): number
    local dx = a.x - b.x
    local dy = a.y - b.y
    local dz = a.z - b.z
    return math.sqrt(dx * dx + dy * dy + dz * dz)
end

function Path.canPlace(
    padIndex: number,
    occupied: { [number]: any },
    coins: number,
    tower: TowerDef?
): (boolean, string?)
    if tower == nil then
        return false, "unknown tower"
    end
    if type(padIndex) ~= "number" or padIndex < 1 or padIndex > #Path.TowerPads or padIndex ~= math.floor(padIndex) then
        return false, "invalid pad"
    end
    if occupied[padIndex] ~= nil then
        return false, "pad occupied"
    end
    if coins < tower.Cost then
        return false, "not enough coins"
    end
    return true, nil
end

return Path
