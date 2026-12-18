--!strict
-- Pure timing grading and catch rolling. rng returns a number in [0, 1).

local CatchTypes = require("./CatchTypes")

export type Config = CatchTypes.Config
export type Grade = CatchTypes.Grade
export type Result = CatchTypes.Result

local CatchRoll = {}

function CatchRoll.evaluateTiming(
    cursor01: number,
    zoneCenter01: number,
    zoneWidth01: number,
    perfectRatio: number?
): Grade
    local half = math.max(zoneWidth01, 0) / 2
    local distance = math.abs(cursor01 - zoneCenter01)
    if distance <= half * (perfectRatio or 0.25) then
        return "perfect"
    elseif distance <= half then
        return "good"
    end
    return "miss"
end

function CatchRoll.rollCatch(config: Config, grade: Grade, luck: number?, rng: (() -> number)?): Result?
    if grade == "miss" then
        return nil
    end
    local random = rng or math.random
    local boost = math.max(luck or 1, 0)
    local total = 0
    local weights: { number } = {}
    for index, fish in ipairs(config.Fish) do
        local tier = CatchTypes.RARITY_TIER[fish.Rarity]
        local weight = CatchTypes.RARITY_WEIGHT[fish.Rarity] * boost ^ tier
        weights[index] = weight
        total += weight
    end
    local pick = random() * total
    local chosen = config.Fish[#config.Fish]
    for index, fish in ipairs(config.Fish) do
        pick -= weights[index]
        if pick < 0 then
            chosen = fish
            break
        end
    end
    local t = random()
    if grade == "perfect" then
        t = math.sqrt(t)
    end
    local weightKg = chosen.MinKg + (chosen.MaxKg - chosen.MinKg) * t
    local shiny = random() < math.clamp(config.ShinyChance * math.max(boost, 1), 0, 1)
    local value = chosen.BaseValue * (0.75 + 0.5 * t) * (shiny and config.ShinyMultiplier or 1)
    return { Fish = chosen, WeightKg = weightKg, Shiny = shiny, ValueCoins = math.floor(value + 0.5), Grade = grade }
end

return CatchRoll
