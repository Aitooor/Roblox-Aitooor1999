--!strict
-- Pure configuration and reward roll logic for the Plaza Meteor Shower event.

export type ShowerReward = {
    kind: "coins" | "essence" | "egg",
    amount: number,
    eggId: string?,
}

local ShowerRules = {
    DURATION = 60,
    INTERVAL = 2.5,
    MAX_ACTIVE = 12,
    AUTO_EVERY = 600,
    MIN_RADIUS = 18,
    MAX_RADIUS = 42,
}

local function lerpInt(minVal: number, maxVal: number, t: number): number
    local clamped = math.clamp(t, 0, 0.999999)
    return minVal + math.floor(clamped * (maxVal - minVal + 1))
end

function ShowerRules.rollReward(randFn: () -> number): ShowerReward
    local r = math.clamp(randFn(), 0, 0.999999)
    if r < 0.55 then
        return { kind = "coins", amount = lerpInt(120, 450, randFn()) }
    elseif r < 0.85 then
        return { kind = "essence", amount = lerpInt(2, 5, randFn()) }
    end
    local eggId = if randFn() < 0.22 then "neon_egg" else "meteor_egg"
    return { kind = "egg", amount = 1, eggId = eggId }
end

function ShowerRules.spawnOffset(randFn: () -> number): (number, number)
    local angle = randFn() * math.pi * 2
    local minR, maxR = ShowerRules.MIN_RADIUS, ShowerRules.MAX_RADIUS
    local radius = minR + math.sqrt(math.clamp(randFn(), 0, 1)) * (maxR - minR)
    return math.cos(angle) * radius, math.sin(angle) * radius
end

return ShowerRules
