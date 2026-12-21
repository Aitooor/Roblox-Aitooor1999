--!strict
-- Pure catalog of 5 mutant eggs.

export type Egg = {
    id: string,
    nameKey: string,
    cost: number,
    hatchSec: number,
    rarityWeights: { [string]: number },
    color: { number },
}

local Eggs = {}

local LIST: { Egg } = {
    {
        id = "meteor_egg",
        nameKey = "egg_meteor",
        cost = 50,
        hatchSec = 5,
        rarityWeights = { Common = 68, Rare = 24, Epic = 6, Mythic = 1.7, Secret = 0.3 },
        color = { 142, 156, 255 },
    },
    {
        id = "crystal_egg",
        nameKey = "egg_crystal",
        cost = 350,
        hatchSec = 8,
        rarityWeights = { Common = 35, Rare = 42, Epic = 17, Mythic = 5, Secret = 1 },
        color = { 82, 232, 255 },
    },
    {
        id = "neon_egg",
        nameKey = "egg_neon",
        cost = 2000,
        hatchSec = 10,
        rarityWeights = { Common = 12, Rare = 34, Epic = 36, Mythic = 14, Secret = 4 },
        color = { 82, 255, 168 },
    },
    {
        id = "galaxy_egg",
        nameKey = "egg_galaxy",
        cost = 12000,
        hatchSec = 12,
        rarityWeights = { Common = 0, Rare = 18, Epic = 42, Mythic = 30, Secret = 10 },
        color = { 188, 108, 255 },
    },
    {
        id = "secret_glitch_egg",
        nameKey = "egg_glitch",
        cost = 65000,
        hatchSec = 15,
        rarityWeights = { Common = 0, Rare = 0, Epic = 25, Mythic = 45, Secret = 30 },
        color = { 255, 58, 138 },
    },
}

local BY_ID: { [string]: Egg } = {}
for _, item in ipairs(LIST) do
    BY_ID[item.id] = item
end

function Eggs.list(): { Egg }
    return LIST
end

function Eggs.byId(id: string): Egg?
    return BY_ID[id]
end

function Eggs.quote(egg: Egg, now: number): (number, number)
    local slot = math.floor(now / 1800)
    if LIST[slot % #LIST + 1].id == egg.id then
        return math.floor(egg.cost * 0.8), (slot + 1) * 1800 - math.floor(now)
    end
    return egg.cost, 0
end

return Eggs
