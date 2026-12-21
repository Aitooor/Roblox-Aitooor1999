--!strict
-- Pure catalog of 7 cosmetic R15 custom avatars (0 stat bonuses).

export type AvatarSpec = {
    id: number,
    name: string,
    cost: number,
    robux: number,
    source: string,
    aura: { number },
}

local Avatars = {}

local function e(id: number, name: string, cost: number, robux: number, source: string, aura: { number }): AvatarSpec
    return { id = id, name = name, cost = cost, robux = robux, source = source, aura = aura }
end

local LIST: { AvatarSpec } = {
    e(1, "Star Explorer", 0, 0, "free", { 188, 136, 255 }),
    e(2, "Crystal Miner", 1500, 99, "coins", { 82, 232, 255 }),
    e(3, "Neon Cyber Cat", 8000, 149, "coins", { 82, 255, 168 }),
    e(4, "Banana Astronaut", 25000, 199, "coins", { 255, 222, 74 }),
    e(5, "Oni Meteor Samurai", 0, 249, "robux", { 166, 98, 255 }),
    e(6, "Glitch Overlord", 0, 349, "robux", { 255, 58, 128 }),
    e(7, "Galaxy Dragon Knight", 0, 399, "pass", { 126, 72, 255 }),
}

local BY_ID: { [number]: AvatarSpec } = {}
for _, item in ipairs(LIST) do
    BY_ID[item.id] = item
end

function Avatars.list(): { AvatarSpec }
    return LIST
end

function Avatars.byId(id: number): AvatarSpec?
    return BY_ID[id]
end

return Avatars
