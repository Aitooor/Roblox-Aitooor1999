--!strict
-- SpinWheel/Wheel: pure weighted prize slice selection and cooldown check.

export type Slice = {
    Id: string,
    Title: string,
    Coins: number,
    Weight: number,
}

local Wheel = {}

Wheel.DEFAULT_COOLDOWN = 60

Wheel.DefaultSlices = {
    { Id = "small", Title = "+15 Coins", Coins = 15, Weight = 45 },
    { Id = "medium", Title = "+35 Coins", Coins = 35, Weight = 30 },
    { Id = "large", Title = "+75 Coins", Coins = 75, Weight = 18 },
    { Id = "jackpot", Title = "+200 Coins", Coins = 200, Weight = 7 },
} :: { Slice }

function Wheel.pick(slices: { Slice }, roll01: number): Slice
    assert(#slices > 0, "slices must not be empty")
    assert(type(roll01) == "number" and roll01 >= 0 and roll01 <= 1, "roll01 must be in [0, 1]")

    local totalWeight = 0
    for _, slice in ipairs(slices) do
        assert(type(slice.Weight) == "number" and slice.Weight > 0, "slice weight must be positive")
        totalWeight += slice.Weight
    end

    local target = roll01 * totalWeight
    local cumulative = 0
    for _, slice in ipairs(slices) do
        cumulative += slice.Weight
        if target <= cumulative then
            return slice
        end
    end

    return slices[#slices]
end

function Wheel.canSpin(lastSpinAt: number?, now: number, cooldown: number): (boolean, number)
    assert(type(now) == "number", "now must be a number")
    assert(type(cooldown) == "number" and cooldown >= 0, "cooldown must be non-negative")

    if lastSpinAt == nil or lastSpinAt <= 0 then
        return true, 0
    end

    local elapsed = now - lastSpinAt
    if elapsed >= cooldown then
        return true, 0
    end

    local remaining = math.ceil(cooldown - elapsed)
    return false, remaining
end

return Wheel
