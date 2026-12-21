--!strict
-- Pure rules for the personal Giant Egg growth, mutation upgrade, and hatch rewards.

local GiantEggRules = {}

GiantEggRules.STAGE_COUNT = 5
GiantEggRules.SCALES = { 1.0, 1.32, 1.68, 2.08, 2.5 }

local MUT_RANK: { [string]: number } = {
    normal = 1,
    gold = 2,
    ice = 3,
    neon = 4,
    rainbow = 5,
    galaxy = 6,
    glitch = 7,
}

local MUT_ENERGY: { [string]: number } = {
    normal = 10,
    gold = 18,
    ice = 26,
    neon = 36,
    rainbow = 50,
    galaxy = 75,
    glitch = 110,
}

function GiantEggRules.mutationRank(mutId: string): number
    return MUT_RANK[mutId] or 1
end

function GiantEggRules.energyGoal(level: number): number
    local lv = math.max(1, math.floor(level))
    return math.floor(40 * (1 + (lv - 1) * 0.65))
end

function GiantEggRules.stageFor(energy: number, goal: number): (number, number)
    local ratio = if goal > 0 then math.clamp(energy / goal, 0, 1) else 0
    local stage = math.clamp(math.floor(ratio * (GiantEggRules.STAGE_COUNT - 1)) + 1, 1, GiantEggRules.STAGE_COUNT)
    return stage, GiantEggRules.SCALES[stage]
end

function GiantEggRules.consumeEssences(essences: { [string]: number }, currentMut: string): (number, string)
    local total = 0
    local bestMut = if MUT_RANK[currentMut] then currentMut else "normal"
    local bestRank = GiantEggRules.mutationRank(bestMut)
    for id, count in pairs(essences) do
        if type(count) == "number" and count > 0 then
            total += (MUT_ENERGY[id] or 10) * math.floor(count)
            local rank = GiantEggRules.mutationRank(id)
            if rank > bestRank then
                bestRank, bestMut = rank, id
            end
        end
    end
    return total, bestMut
end

function GiantEggRules.hatchRewardCoins(level: number, mutMult: number): number
    local lv = math.max(1, math.floor(level))
    local mult = if type(mutMult) == "number" and mutMult > 0 then mutMult else 1
    return math.floor(250 * lv * mult)
end

return GiantEggRules
