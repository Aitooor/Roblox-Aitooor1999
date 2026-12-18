--!strict
-- Pure attribute point costs, level budgets, raise stepping and XP curves.

local Points = {}

Points.STAT_KEYS = { "STR", "AGI", "VIT", "INT", "DEX", "LUK" }

local DEFAULT_CAP = 99

function Points.cost(value: number): number
    return 1 + math.floor(value / 10)
end

function Points.budget(level: number): number
    local b = level - 1
    return 4 * b + math.floor(690 * b * b / 9604)
end

function Points.raise(current: number, points: number, steps: number, maxValue: number?): (number, number)
    local cap = maxValue or DEFAULT_CAP
    local sum, n = 0, 0
    while n < steps and current + n < cap do
        local price = Points.cost(current + n)
        if sum + price > points then
            break
        end
        sum += price
        n += 1
    end
    return n, sum
end

function Points.curve(b: number): number
    return 38 + 9 * b + b * b + 7 * math.max(0, b - 8) ^ 2 + math.floor(math.max(0, b - 14) ^ 3 * 1.65)
end

function Points.need(baseLevel: number, jobLevel: number, isNovice: boolean): (number, number)
    local j = jobLevel - 1
    local baseNeed = Points.curve(baseLevel - 1)
    local jobNeed = if isNovice
        then math.ceil(Points.curve(j) * 0.47)
        else 40 + 25 * j + 12 * j * j + math.floor(j ^ 3 * 1.65)
    return baseNeed, jobNeed
end

return Points
