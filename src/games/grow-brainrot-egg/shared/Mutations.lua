--!strict
-- Pure mutation catalog and weighted roll helper (no Roblox APIs).

export type Mutation = {
    id: string,
    nameKey: string,
    mult: number,
    weight: number,
    color: { number },
}

local Mutations = {}

local LIST: { Mutation } = {
    { id = "normal", nameKey = "mut_normal", mult = 1, weight = 100, color = { 210, 215, 230 } },
    { id = "gold", nameKey = "mut_gold", mult = 2, weight = 40, color = { 255, 206, 56 } },
    { id = "ice", nameKey = "mut_ice", mult = 3, weight = 25, color = { 108, 224, 255 } },
    { id = "neon", nameKey = "mut_neon", mult = 5, weight = 14, color = { 82, 255, 168 } },
    { id = "rainbow", nameKey = "mut_rainbow", mult = 8, weight = 6, color = { 255, 96, 198 } },
    { id = "galaxy", nameKey = "mut_galaxy", mult = 15, weight = 2.5, color = { 166, 98, 255 } },
    { id = "glitch", nameKey = "mut_glitch", mult = 25, weight = 0.8, color = { 255, 58, 128 } },
}

local BY_ID: { [string]: Mutation } = {}
for _, item in ipairs(LIST) do
    BY_ID[item.id] = item
end

function Mutations.list(): { Mutation }
    return LIST
end

function Mutations.byId(id: string): Mutation?
    return BY_ID[id]
end

function Mutations.roll(rng: () -> number, luckMult: number?, climateBonus: number?): Mutation
    local luck = if type(luckMult) == "number" and luckMult > 0 then luckMult else 1
    local bonus = if type(climateBonus) == "number" and climateBonus > 0 then climateBonus else 1
    local boosted: { { item: Mutation, w: number } } = {}
    local total = 0
    for _, item in ipairs(LIST) do
        local w = if item.id == "normal" then item.weight else item.weight * luck * bonus
        total += w
        table.insert(boosted, { item = item, w = w })
    end
    local pick = rng() * total
    local acc = 0
    for _, entry in ipairs(boosted) do
        acc += entry.w
        if pick <= acc then
            return entry.item
        end
    end
    return LIST[1]
end

return Mutations
