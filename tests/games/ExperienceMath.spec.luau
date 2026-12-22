--!strict
local Assert = require("../../src/test/testkit/Assert")
local shared = "../../src/games/grow-brainrot-egg/shared/"
local Eggs = require(shared .. "Eggs")
local Pets = require(shared .. "Brainrots")
local Mutations = require(shared .. "Mutations")
local Odds = require(shared .. "EggOdds")
local accrue = require(shared .. "IncomeRate")

for _, egg in Eggs.list() do
    for _, luck in { 1, 4 } do
        local sum = 0
        for _, result in Odds.outcomes(egg, Pets.list(), Mutations.list(), luck, nil) do
            sum += result.percent
        end
        Assert.isTrue(math.abs(sum - 100) < 0.00001, "outcome probabilities sum to 100")
    end
end
for _, result in Odds.outcomes(Eggs.list()[1], Pets.list(), Mutations.list(), 2, "gold") do
    Assert.equal(result.mutation, "gold", "selected essence guarantees mutation")
end
local coins, carry = accrue(3, 0.5, 0)
Assert.equal(coins, 1, "fractional tick")
local nextCoins, remainder = accrue(3, 0.5, carry)
Assert.equal(nextCoins, 2, "fractional income carries forward")
Assert.equal(remainder, 0, "no lost income")
print("Experience math tests passed")
